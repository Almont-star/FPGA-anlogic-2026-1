import fs from "node:fs/promises";
import path from "node:path";
import { pathToFileURL } from "node:url";
import { Presentation, PresentationFile } from "@oai/artifact-tool";

const SKILL_DIR = process.env.SKILL_DIR;
const RUNTIME_PYTHON = process.env.RUNTIME_PYTHON;
const workspaceDir = process.env.WORKSPACE_DIR;
const TMP_DIR = path.join(workspaceDir, "ppt_build", ".codex-finalizer");
const FINAL_PPTX = path.join(workspaceDir, "deliverables", "赛题二_BitBlt_无开发板阶段汇报.pptx");
const sourceRoot = "C:/Users/35087/Desktop/FPGA-local-tools/workspaces/efinix-ti60-soc/projects/task2-bitblt/poc";
const font = "SimHei";

const { finalizePresentation } = await import(pathToFileURL(
  path.join(SKILL_DIR, "container_tools", "artifact_tool_utils.mjs"),
).href);

await fs.mkdir(TMP_DIR, { recursive: true });
await fs.mkdir(path.dirname(FINAL_PPTX), { recursive: true });

const ppt = Presentation.create({ slideSize: { width: 1280, height: 720 } });
const C = { navy: "#103B66", blue: "#1F6FAE", cyan: "#55B6D7", light: "#EEF5FA", ink: "#18344D", gray: "#5E7180", green: "#0F8A6B", orange: "#D87918", white: "#FFFFFF", line: "#BCD0DF" };

function shape(slide, geometry, x, y, w, h, fill, line = "none") {
  return slide.shapes.add({ geometry, position: { left: x, top: y, width: w, height: h }, fill, line: line === "none" ? { fill: "none", width: 0 } : { fill: line, width: 1 } });
}
function text(slide, value, x, y, w, h, size = 22, opts = {}) {
  const t = shape(slide, "textbox", x, y, w, h, "none");
  t.text = value;
  t.text.style = { typeface: font, fontSize: size, color: opts.color ?? C.ink, bold: opts.bold ?? false, autoFit: "none", alignment: opts.alignment ?? "left" };
  return t;
}
function header(slide, title, n) {
  slide.background.fill = C.white;
  shape(slide, "rect", 0, 0, 1280, 92, C.navy);
  text(slide, title, 62, 24, 1040, 46, 30, { color: C.white, bold: true });
  shape(slide, "rect", 62, 102, 110, 5, C.cyan);
  text(slide, `易灵思赛题二  |  无开发板阶段`, 62, 680, 420, 22, 13, { color: C.gray });
  text(slide, String(n), 1170, 680, 46, 22, 13, { color: C.gray, alignment: "right" });
}
function note(slide, value) { slide.speakerNotes.textFrame.setText(value); }
function bullet(slide, value, x, y, w, color = C.ink) { text(slide, `• ${value}`, x, y, w, 30, 19, { color }); }
function stage(slide, label, desc, x, y, w, color) {
  shape(slide, "roundRect", x, y, w, 92, color, color);
  text(slide, label, x + 14, y + 14, w - 28, 26, 20, { color: C.white, bold: true, alignment: "center" });
  text(slide, desc, x + 12, y + 48, w - 24, 28, 14, { color: C.white, alignment: "center" });
}

// 1. Cover
{
  const s = ppt.slides.add(); s.background.fill = C.navy;
  shape(s, "rect", 0, 0, 28, 720, C.cyan);
  shape(s, "ellipse", 900, 60, 260, 260, "#1D5688");
  shape(s, "ellipse", 1000, 330, 150, 150, "#2A729C");
  text(s, "易灵思赛题二", 88, 118, 520, 50, 28, { color: C.cyan, bold: true });
  text(s, "RISC-V + BitBlt\n二维图形加速器", 84, 188, 770, 156, 50, { color: C.white, bold: true });
  text(s, "无开发板阶段成果与上板准备", 88, 380, 650, 40, 25, { color: "#D9EAF5" });
  shape(s, "rect", 88, 492, 590, 2, C.cyan);
  text(s, "汇报人：[姓名]    班级：[班级]    日期：[日期]", 88, 522, 760, 28, 18, { color: "#D9EAF5" });
  note(s, "基于项目内 RTL、测试台、RISC-V 驱动与 Efinity 综合报告。封面信息为可编辑占位符。");
}

// 2. Goals
{
  const s = ppt.slides.add(); header(s, "任务目标", 2);
  text(s, "赛题核心：让 RISC-V 通过 APB 配置 FPGA 图形加速器，在帧缓冲中完成二维像素操作。", 62, 136, 1100, 38, 22, { color: C.ink });
  stage(s, "矩形填色", "RGB565 颜色填入指定区域", 76, 238, 300, C.blue);
  shape(s, "rightArrow", 396, 269, 72, 30, C.cyan);
  stage(s, "图块搬运", "支持普通与重叠区域复制", 490, 238, 300, C.green);
  shape(s, "rightArrow", 810, 269, 72, 30, C.cyan);
  stage(s, "双缓冲显示", "完成后切换后帧基址", 904, 238, 300, C.orange);
  text(s, "第一版固定范围", 76, 420, 250, 30, 23, { bold: true, color: C.navy });
  bullet(s, "像素格式为 RGB565。", 76, 468, 1020);
  bullet(s, "暂不加入透明色、Alpha 混合和突发传输优化。", 76, 512, 1020);
  bullet(s, "无开发板阶段以可复现的电脑仿真验证核心功能。", 76, 556, 1020);
  note(s, "功能范围来自 task2-bitblt/poc/rtl/bitblt.v 与测试台。 ");
}

// 3. Architecture
{
  const s = ppt.slides.add(); header(s, "系统架构与后续数据通路", 3);
  text(s, "蓝色部分已完成并验证，灰色部分已有官方参考工程，等待整板集成与开发板验证。", 62, 130, 1110, 32, 20, { color: C.gray });
  stage(s, "RISC-V 软件", "C 驱动写寄存器", 62, 255, 175, C.blue);
  shape(s, "rightArrow", 248, 286, 56, 28, C.cyan);
  stage(s, "APB", "寄存器命令", 316, 255, 145, C.blue);
  shape(s, "rightArrow", 472, 286, 56, 28, C.cyan);
  stage(s, "BitBlt 核", "状态机与像素操作", 540, 255, 185, C.blue);
  shape(s, "rightArrow", 736, 286, 56, 28, C.line);
  stage(s, "AXI / DDR", "帧缓冲访问", 804, 255, 175, "#8C9BA6");
  shape(s, "rightArrow", 990, 286, 56, 28, C.line);
  stage(s, "HDMI", "读帧与显示", 1060, 255, 150, "#8C9BA6");
  text(s, "已验证", 62, 396, 110, 26, 18, { bold: true, color: C.green });
  text(s, "APB 寄存器、填色、复制、随机等待内存、RISC-V 驱动编译、Ti60F225 核心综合", 176, 396, 920, 28, 18);
  text(s, "待上板", 62, 458, 110, 26, 18, { bold: true, color: C.orange });
  text(s, "DDR3 校准、AXI 仲裁、HDMI 像素时钟和 TMDS 输出、真实显示器兼容性", 176, 458, 920, 28, 18);
  note(s, "官方参考：baseline/rtl/ddr3_example_top.v 暴露 io_apbSlave_0；reference/Ti60F225_DemoBoard_v4/03_hdmi_tx_demo 提供 HDMI TX 示例。 ");
}

// 4. Files
{
  const s = ppt.slides.add(); header(s, "工程组成与软件分工", 4);
  const rows = [
    ["rtl/", "bitblt.v 是 FPGA 加速器；bitblt_synth_top.v 用于独立综合", "Efinity"],
    ["tb/", "tb_bitblt.sv 模拟 APB、帧缓冲和 DDR 等待", "Questa"],
    ["sw/", "RISC-V 驱动、寄存器定义与最小演示程序", "RISC-V IDE"],
    ["sim/", "自动仿真、图形界面仿真和教师波形脚本", "Questa"],
    ["evidence/", "前后帧图像、VCD 波形与验证摘要", "资源管理器"],
    ["baseline/", "官方 Ti60F225 SoC 与 DDR 参考工程", "Efinity"],
  ];
  text(s, "位置", 72, 138, 180, 28, 20, { bold: true, color: C.navy });
  text(s, "作用", 288, 138, 650, 28, 20, { bold: true, color: C.navy });
  text(s, "主要工具", 1005, 138, 190, 28, 20, { bold: true, color: C.navy });
  rows.forEach((r, i) => {
    const y = 184 + i * 70;
    shape(s, "rect", 62, y - 8, 1140, 55, i % 2 ? "#F6F9FC" : "#EAF3F9");
    text(s, r[0], 76, y + 4, 178, 23, 18, { bold: true, color: C.blue });
    text(s, r[1], 288, y + 4, 650, 23, 17);
    text(s, r[2], 1005, y + 4, 185, 23, 17, { color: C.gray });
  });
  note(s, "详见项目导览.md。 ");
}

// 5. Registers
{
  const s = ppt.slides.add(); header(s, "核心变量与寄存器", 5);
  text(s, "软件写入参数寄存器，BitBlt 在启动时锁存为工作变量，避免任务运行中被新命令破坏。", 62, 130, 1120, 30, 20, { color: C.gray });
  const regs = [
    ["CTRL 0x00", "START 启动；COPY 选择复制或填色"],
    ["STATUS 0x04", "BUSY 工作中；DONE 完成；ERROR 非法尺寸"],
    ["SRC / DST", "源和目标图块的首像素字节地址"],
    ["STRIDE / SIZE", "每行字节数；宽和高均以像素为单位"],
    ["COLOR", "RGB565，例如红色 F800"],
    ["DISPLAY_BASE", "下一帧 HDMI 应读取的帧缓冲基址"],
  ];
  regs.forEach((r, i) => {
    const col = i % 2; const row = Math.floor(i / 2); const x = 72 + col * 570; const y = 205 + row * 120;
    shape(s, "roundRect", x, y, 530, 90, C.light, C.line);
    text(s, r[0], x + 20, y + 18, 180, 25, 20, { bold: true, color: C.blue });
    text(s, r[1], x + 20, y + 49, 480, 22, 16, { color: C.ink });
  });
  text(s, "关键运行变量", 72, 580, 260, 28, 21, { bold: true, color: C.navy });
  text(s, "busy_reg / done_reg 表示任务状态；row_work / col_work 指向当前像素；backward_work 处理重叠复制。", 72, 620, 1080, 28, 18);
  note(s, "寄存器定义来自 sw/bitblt_driver.h；变量说明详见 变量与寄存器说明.md。 ");
}

// 6. Verification
{
  const s = ppt.slides.add(); header(s, "自动验证方法", 6);
  stage(s, "发出命令", "测试台模拟 RISC-V 写 APB", 82, 212, 210, C.blue);
  shape(s, "rightArrow", 310, 244, 68, 28, C.cyan);
  stage(s, "执行 BitBlt", "填色或复制 RGB565 像素", 398, 212, 210, C.green);
  shape(s, "rightArrow", 626, 244, 68, 28, C.cyan);
  stage(s, "随机等待", "DDR 每次等待 0 至 7 拍", 714, 212, 210, C.orange);
  shape(s, "rightArrow", 942, 244, 68, 28, C.cyan);
  stage(s, "逐像素比较", "与 golden reference 比对", 1030, 212, 170, C.blue);
  text(s, "验证规则", 82, 396, 180, 28, 22, { bold: true, color: C.navy });
  bullet(s, "任何像素不一致，测试台立即累计错误并以 $fatal 失败。", 82, 446, 1030);
  bullet(s, "mem_ready 为 0 时，地址、写数据和读写方向必须保持稳定。", 82, 490, 1030);
  bullet(s, "覆盖普通复制、正向和反向重叠复制、非法尺寸与双缓冲切换。", 82, 534, 1030);
  note(s, "验证方法和场景来自 tb/tb_bitblt.sv 与 evidence/验证摘要.md。 ");
}

// 7. Evidence
{
  const s = ppt.slides.add(); header(s, "验证结果与综合资源", 7);
  text(s, "严格仿真全部通过", 72, 135, 350, 34, 27, { bold: true, color: C.green });
  const log = "ALL TESTS PASS\n1809 次存储器握手\n93.340 us 仿真时间\n编译 Errors: 0, Warnings: 0";
  shape(s, "roundRect", 72, 190, 460, 184, "#102A43", "#102A43");
  text(s, log, 100, 220, 400, 130, 22, { color: C.white, bold: true });
  text(s, "Ti60F225 核心综合", 72, 438, 340, 28, 23, { bold: true, color: C.navy });
  text(s, "692 LUT4     408 FF     4 DSP48", 72, 482, 520, 32, 23, { color: C.blue, bold: true });
  text(s, "只综合 BitBlt 核，不等同于完整整板布局布线。", 72, 534, 540, 26, 16, { color: C.gray });
  const imageBytes = await fs.readFile(`${sourceRoot}/evidence/after_preview.png`);
  s.images.add({ blob: imageBytes, contentType: "image/png", alt: "严格仿真后的 RGB565 后帧预览", fit: "contain", position: { left: 672, top: 158, width: 500, height: 410 }, geometry: "roundRect", borderRadius: "rounded-xl" });
  text(s, "仿真得到的后帧预览", 760, 590, 340, 26, 17, { color: C.gray, alignment: "center" });
  note(s, "仿真数据：2026-09-18 用户实际运行的 Questa Transcript；资源：efinity/outflow/bitblt_poc.map.rpt；图片：evidence/after_preview.png。 ");
}

// 8. Roadmap
{
  const s = ppt.slides.add(); header(s, "完成度与上板路线", 8);
  text(s, "当前阶段已经证明核心功能可实现；整板显示仍需要开发板进行物理验证。", 62, 132, 1120, 32, 21, { color: C.ink });
  const steps = [
    ["当前", "RTL 功能、随机等待、驱动编译、核心综合", C.green],
    ["阶段 2", "接入 SoC APB 与 AXI/DDR 适配器", C.blue],
    ["阶段 3", "运行官方 DDR3 校准与内存读写测试", C.orange],
    ["阶段 4", "接入 HDMI 读帧，在消隐期切换双缓冲", "#8C9BA6"],
  ];
  steps.forEach((r, i) => { const x = 72 + i * 290; stage(s, r[0], r[1], x, 240, 250, r[2]); if (i < 3) shape(s, "rightArrow", x + 256, 270, 28, 22, C.cyan); });
  text(s, "给老师的结论", 72, 420, 220, 28, 23, { bold: true, color: C.navy });
  bullet(s, "核心算法、接口和 FPGA 实现路径已有自动化证据。", 72, 470, 1060);
  bullet(s, "DDR3 物理校准、HDMI 电气时序和真实画面必须等拿板后验收。", 72, 518, 1060);
  bullet(s, "下一份可交付成果是接入官方参考工程后的系统级仿真与整板综合报告。", 72, 566, 1060);
  note(s, "上板路线来自 板级集成准备.md。 ");
}

const candidatePath = path.join(TMP_DIR, "candidate.pptx");
await (await PresentationFile.exportPptx(ppt)).save(candidatePath);

const requirements = { explicitTotalSlideCount: 8, requiredNativeTableOwnerSlides: [], requiredNativeChartOwnerSlides: [] };
const fontPolicy = { basis: "design", families: [font] };
await finalizePresentation({
  ...requirements,
  workspaceDir,
  candidatePath,
  finalPath: FINAL_PPTX,
  pythonExecutable: RUNTIME_PYTHON,
  integrityValidatorPath: path.join(SKILL_DIR, "container_tools", "inspect_presentation_package_integrity.py"),
  layoutValidatorPath: path.join(SKILL_DIR, "container_tools", "inspect_presentation_layout_geometry.py"),
  layoutArgs: ["--expected-slide-size-emu", "12192000,6858000", "--validate-bullet-geometry", "--validate-heading-fit"],
  requiredNativeTableOwnerSlides: [],
  fontPolicy,
  verifyArtifactToolImport: true,
  receiptPath: path.join(TMP_DIR, "validation.json"),
});
console.log(FINAL_PPTX);
