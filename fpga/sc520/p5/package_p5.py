from pathlib import Path
from collections import Counter
import argparse,hashlib,json,re,shutil,zipfile

CASE=Path(__file__).resolve().parent
ROOT=CASE/'color_tone'
WORKSPACE=CASE.parents[2]
OUT=WORKSPACE/'bitstream_archive/test_versions/sc520_P5_pre_tone_20261013'
P4=WORKSPACE/'bitstream_archive/test_versions/sc520_P4_temporal_20261013'
P3=WORKSPACE/'bitstream_archive/test_versions/sc520_P3_frame_awb_20261012'
parser=argparse.ArgumentParser()
parser.add_argument('--build-tag',default='pre_tone_r5')
args=parser.parse_args()
assert re.fullmatch(r'pre_tone_r\d+',args.build_tag)
BUILD=ROOT/'fpga/xt_vision/td_project'/args.build_tag

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def write(p,value):p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(value,indent=2,ensure_ascii=False),encoding='utf-8')
def copy(a,b):b.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(a,b)
def protect():
    checked={}
    for parent in [P3,P4]:
        for line in (parent/'SHA256SUMS.txt').read_text(encoding='utf-8-sig').splitlines():
            digest,name=line.split('  ',1)
            p=parent/name
            assert p.resolve().is_relative_to(parent.resolve()) and sha(p)==digest.lower(),p
        for p in parent.rglob('*'):
            if p.is_file():checked[str(p)]=sha(p)
    return checked

protected=protect()
assert (BUILD/'phy_1/.bitgen.end.f').is_file(),'Build not complete'
assert 'TD build completed:' in (CASE/('build_'+args.build_tag.split('_')[-1]+'.log')).read_text(encoding='utf-8-sig',errors='replace')
inputs=read(BUILD/'source_manifest.json')
assert len(inputs)==231
assert all(sha(ROOT/p['Path'])==p['SHA256'].lower() for p in inputs)
old={p['Path']:p['SHA256'].lower() for p in read(P4/'reports/source_manifest.json')}
current={p['Path']:p['SHA256'].lower() for p in inputs}
changed=sorted(p for p in old if old[p]!=current[p])
assert changed==sorted(['fpga/xt_vision/td_project/camera_to_dsi_display.al','fpga/xt_vision/td_project/camera_to_dsi_display.sdc',
                       'fpga/xt_vision/user_source/hdl_source/design_top_wrapper.v','fpga/xt_vision/user_source/hdl_source/isp/isp_top.v']),changed
assert set(current)-set(old)=={'fpga/rtl/app/sc520_rgb_denoise_4.v'}
timing_text=(BUILD/'phy_1/camera_to_dsi_display_pr.timing').read_text()
assert 'Routed' in timing_text and 'Both (Slow and Fast)' in timing_text
timing={k:float(re.search(r'\b'+k+r':\s*([-\d.]+)ns',timing_text)[1]) for k in ['SWNS','STNS','HWNS','HTNS']}
timing['coverage']=float(re.search(r'STA coverage\s*:\s*([\d.]+)%',timing_text)[1])
assert timing['SWNS']>=0 and timing['HWNS']>=0 and timing['STNS']==timing['HTNS']==0,timing
area=(BUILD/'phy_1/camera_to_dsi_display_phy.area').read_text()
resources={k:int(re.search(r'^#'+k+r'\s+(\d+)',area,re.M)[1]) for k in ['lut6','reg','slice','eram','dsp']}
assert resources['slice']<=21216 and 'u_pre_tone_denoise' in area
assert 'u_noise_raw_center' not in area and 'u_sc520_noise_mailbox' not in area,'Measurement logic still consumes hardware'

unit=read(CASE/'pre_tone_tests/result.json')
assert unit['result']=='PASS'
for p,h in unit['sources'].items():assert sha(CASE/p)==h,p
for test in unit['tests']:
    for p,h in test['files'].items():assert sha(CASE/'pre_tone_tests'/p)==h,p
integration=CASE/'temporal_integration/Questa_p5_final'
assert read(integration/'summary.json')['result']=='PASS'
for p in read(integration/'inputs.json'):assert sha(Path(p['path']))==p['sha256'],p
assert 'P5 pre-tone filter enabled_pixels3717120 bypass_pixels20480' in (integration/'run.log').read_text(errors='replace')
app=read(CASE/'app_result.json')
assert app['result']=='PASS' and len(app['tests'])==9
for p,h in app['sources'].items():assert sha(CASE/p)==h,p
for p,h in app['files'].items():assert sha(CASE/p)==h,p
assert sha(CASE/'app_final_r5.log')==app['console_sha256']

warnings=[]
for stage in ['syn_1','phy_1']:
    for line in (BUILD/stage/'console.log').read_text(errors='replace').splitlines():
        if re.match(r'\w+-\d+ (?:CRITICAL-)?WARNING:',line):warnings.append(dict(stage=stage,text=line))
def normalized(line):return re.sub(r'\.v\(\d+\)',r'.v(#)',line)
parent_warnings=read(P4/'reports/warnings.json')
delta=Counter((p['stage'],normalized(p['text'])) for p in warnings)
delta.subtract(Counter((p['stage'],normalized(p['text'])) for p in parent_warnings))
added=[dict(stage=s,text=t,count=n) for (s,t),n in sorted(delta.items()) if n>0]
bit=BUILD/'phy_1/camera_to_dsi_display.bit'
release=dict(identity='P5',osd='F60',default_probe=0,parent='P4',base_main='9669feb44cb9027e9a42991c4b0ed5e27d5b56ac',
             build_tag=args.build_tag,bit='sc520_P5_pre_tone.bit',sha256=sha(bit),input_count=len(inputs),changed_inputs=changed,
             added_inputs=sorted(set(current)-set(old)),timing=timing,resources=resources,hardware='NOT_RUN',actual_fps='NOT_MEASURED',
             tests=['pre_tone_tests/result.json','temporal_integration/Questa_p5_final/summary.json','app_result.json'],
             measurement_panel=False,filter_latency_edge_delta=3,filter_range=16,
             limitations=['Synthetic noise performance is not measured board SNR.','Causal filtering can soften low-contrast textures.','Large isolated outliers outside the range gate can remain.',
                          'Fixed unity modes can look green; spatial pink-edge correction is not added.','Inherited IO delay/I2C clock/CDC coverage limitations remain.','No physical FPGA programming or stability/fps measurement performed.'])
metrics=unit['tests'][1]['metrics']
warning_lines='\n'.join(f'- {p["stage"]} ×{p["count"]}: {p["text"]}' for p in added) or '- 无新增告警文本（行号已归一化）。'
report=f'''# SC520 P5 实现与验证

P4实拍在RAW阶段已有帧差，T2固定白平衡后RGB仍有变化，T4合成静态输入D/X全零。以上缩小了排查范围，不能唯一证明传感器噪声或排除实拍数据相关处理问题。P5在AWB/tone前加入四像素RGB联合邻域均值；其余曝光、增益、RAW黑位/滤波、AWB、tone与应用算法保持P4源码。

为满足器件容量，本版移除P4统计器的物理使用、800位统计mailbox与左下五组测量HUD。ISP仍保留可仿真的统计输出端口，板卡顶层不连接它们，实际综合已优化掉这些实例；整条ISP测试中五组静态快照仍可核对，但不能据此说板上仍有该面板。摄像头状态、RGB诊断、警戒ROI和应用检测保留。末级HDMI降噪与旧Logo/CNT继续关闭。T6/T7仅旁路新滤波，流水延迟一致；T2/T7固定白平衡用于受控比较。

## 当前实现

构建 `{args.build_tag}` 完成综合、布局布线和bitgen，源输入231项，打包前后哈希一致。
Routed Slow/Fast setup **{timing['SWNS']:+.3f}ns**，hold **{timing['HWNS']:+.3f}ns**，TNS均0；STA覆盖 **{timing['coverage']:.2f}%**。
资源：{resources}。bit SHA-256：`{sha(bit)}`。

此前r1/r2/r3推断缓存回退为逻辑RAM，r4改用显式PH1P块RAM后仍超过Slice容量，均未交付。当前实现为腾出新滤波空间移除了P4测量逻辑，未放宽视频时钟约束。两个RGB行缓存使用PH1P_LOGIC_ERAM，第一行端口B显式READBEFOREWRITE，第二行延后一拍写入已读出的旧行，地址与数据同步；首两行、首两列排除旧帧数据。仿真使用受限的独立行为RAM模型，不能代替硅片模型或板级验证。

## 新测试

- 独立二维像素数组金值：12组小帧场景（含一次中途复位）、2个完整1280×720含噪帧。核对每拍像素与valid/user/last，覆盖RGB统一门控、lane/word跨界、上下/左右边界、DC、黑白/高饱和度、硬边界、单像素高对比线、渐变、间隙、帧中控制变化、SOF独立与同valid。
- 随机种子52020261013，平坦RGB加入独立均匀±8码扰动，输入RMS约4.90，输出约1.75–1.77，最大平均偏差{max(abs(x) for m in metrics for x in m['mean_bias']):.4f}码。高对比边界/细线逐像素保持。该模拟不能代表实拍噪声分布、相关性或实际降噪倍数。
- Questa真实ISP：4个原生720p帧，静态重复RGB921600像素、tone后RGB金值921600像素，DDR打包独立核对；另5组短帧覆盖固定/自动白平衡、tone旁路以及T6/T7新滤波旁路。新滤波启用3717120像素、旁路20480像素，9次AWB帧边界原子增益，10组静态统计快照。29条继承的TB/供应商接口告警，0错误。
- 应用Icarus回归9项：{', '.join(app['tests'])}。旧wrapper测试的HDMI延迟预期从1660改为P4/P5的两级寄存edge delta=1；保留原有应用、按键、开关、检测、报警与完整帧断言。测试使用理想时钟/后tone注入，物理PHY/DDR为黑盒。

测试源码、金值向量、哈希和日志见validation。当前测试不等同于所有真实场景通过，也不宣称已消除板上花斑。

## 告警及约束边界

下面是相对P4归一化源行号后的新增/改变告警；完整原文和实现约束检查在reports。

{warning_lines}

正setup/hold只覆盖已约束路径。继承的部分I/O delay缺失、I2C派生时钟覆盖和异步mailbox约束优先级边界仍存在，不能宣称完整CDC或板级电气签核。只删除已移除noise mailbox的两条专属约束，其他P4约束不变。

## 实物状态

P5本次硬件测试NOT_RUN，实际帧率NOT_MEASURED，摄像头时钟继承约23.81MHz，720p60仍为标称。请按README下载SRAM，比较T2/T7的同一静止场景；之后回T0评价正常颜色下的颗粒、亮度和文字。粉边未作专门校准。P3/P4原交付哈希保持，rollback保存两版bit。
'''
assert not OUT.exists(),'Delivery already exists; inspect before replacing'
OUT.mkdir(parents=True)
copy(bit,OUT/release['bit'])
copy(P4/'sc520_P4_temporal.bit',OUT/'rollback/sc520_P4_temporal.bit')
copy(P3/'sc520_P3_frame_awb.bit',OUT/'rollback/sc520_P3_frame_awb.bit')
copy(CASE/'README_P5.md',OUT/'README.md')
(CASE/'REPORT_P5.md').write_text(report,encoding='utf-8')
copy(CASE/'REPORT_P5.md',OUT/'REPORT.md')
write(OUT/'release.json',release)
write(OUT/'reports/source_manifest.json',inputs)
write(OUT/'reports/warnings.json',warnings)
write(OUT/'reports/warning_delta.json',added)
write(OUT/'reports/protected_parents.json',protected)
for stage in ['syn_1','phy_1']:
    for p in (BUILD/stage).iterdir():
        if p.is_file() and (p.suffix in ('.timing','.area','.cfg','.rpt') or p.name=='console.log'):copy(p,OUT/'reports'/stage/p.name)
for name in ['formal_project_hash.json','base_commit.txt']:copy(BUILD/name,OUT/'reports'/name)
copy(CASE/('build_'+args.build_tag.split('_')[-1]+'.log'),OUT/'reports/build.log')
for folder in ['pre_tone_tests/small_r4','pre_tone_tests/native_r4','temporal_integration/Questa_p5_final','app_final_r5']:
    for p in (CASE/folder).iterdir():
        if p.is_file() and p.suffix in ('.hex','.log','.json','.v'):copy(p,OUT/'validation'/p.relative_to(CASE))
for name in ['pre_tone_tests/result.json','app_result.json','app_final_r5.log']:copy(CASE/name,OUT/'validation'/name)

names={'color_tone/'+p['Path'] for p in inputs}
for folder in ['color_tone/fpga/sim','test_fixtures']:
    for p in (CASE/folder).rglob('*'):
        if p.is_file() and p.suffix in ('.v','.sv','.py','.ps1','.vh'):names.add(p.relative_to(CASE).as_posix())
for folder in ['pre_tone_tests','temporal_integration']:
    for p in (CASE/folder).iterdir():
        if p.is_file() and p.suffix in ('.v','.py'):names.add(p.relative_to(CASE).as_posix())
names.update(['verify_app.py','package_p5.py','validate_p5.py','color_tone/fpga/scripts/build_td.ps1'])
archive=OUT/'sources/sc520_P5_sources.zip';archive.parent.mkdir()
with zipfile.ZipFile(archive,'w',zipfile.ZIP_DEFLATED) as z:
    for name in sorted(names):z.write(CASE/name,name)
    z.writestr('README.md',(CASE/'README_P5.md').read_bytes())
    z.writestr('REPORT.md',(CASE/'REPORT_P5.md').read_bytes())
    z.writestr('relocate_project.py',(CASE/'relocate_project_p5.py').read_bytes())
    z.writestr('source_snapshot_manifest.json',json.dumps(inputs,indent=2))
with zipfile.ZipFile(archive) as z:
    for p in inputs:assert hashlib.sha256(z.read('color_tone/'+p['Path'])).hexdigest()==p['SHA256'].lower()
files=[dict(path=p.relative_to(OUT).as_posix(),bytes=p.stat().st_size,sha256=sha(p)) for p in sorted(OUT.rglob('*')) if p.is_file()]
write(OUT/'package_manifest.json',files)
(OUT/'SHA256SUMS.txt').write_text(''.join(p['sha256']+'  '+p['path']+'\n' for p in files)+sha(OUT/'package_manifest.json')+'  package_manifest.json\n',encoding='utf-8')
assert protect()==protected
assert all(sha(ROOT/p['Path'])==p['SHA256'].lower() for p in inputs)
print(json.dumps(release,ensure_ascii=False,indent=2))
