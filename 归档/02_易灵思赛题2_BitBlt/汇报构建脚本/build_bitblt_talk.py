from docx import Document
from docx.shared import Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.section import WD_SECTION
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.enum.style import WD_STYLE_TYPE

OUT = r"C:\Users\35087\Desktop\FPGA-gaoyun-2026-1\deliverables\赛题二 BitBlt 汇报讲稿.docx"


def set_font(run, size=None, bold=None, color=None):
    run.font.name = "SimHei"
    run._element.rPr.rFonts.set(qn("w:eastAsia"), "SimHei")
    run._element.rPr.rFonts.set(qn("w:ascii"), "Arial")
    run._element.rPr.rFonts.set(qn("w:hAnsi"), "Arial")
    if size:
        run.font.size = Pt(size)
    if bold is not None:
        run.bold = bold
    if color:
        run.font.color.rgb = RGBColor(*color)


def shade(cell, fill):
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:fill"), fill)
    tc_pr.append(shd)


def border_cell(cell, color="D9D9D9"):
    tc_pr = cell._tc.get_or_add_tcPr()
    borders = OxmlElement("w:tcBorders")
    for edge in ("top", "left", "bottom", "right"):
        node = OxmlElement(f"w:{edge}")
        node.set(qn("w:val"), "single")
        node.set(qn("w:sz"), "6")
        node.set(qn("w:color"), color)
        borders.append(node)
    tc_pr.append(borders)


def add_text(p, text, size=11, bold=False, color=None):
    r = p.add_run(text)
    set_font(r, size, bold, color)
    return r


def clear_paragraph_borders(p):
    p_pr = p._p.get_or_add_pPr()
    for node in list(p_pr):
        if node.tag == qn("w:pBdr"):
            p_pr.remove(node)
    borders = OxmlElement("w:pBdr")
    for edge in ("top", "left", "bottom", "right", "between", "bar"):
        node = OxmlElement(f"w:{edge}")
        node.set(qn("w:val"), "nil")
        borders.append(node)
    p_pr.append(borders)


def add_body(doc, text, indent=False):
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(6)
    p.paragraph_format.line_spacing = 1.35
    if indent:
        p.paragraph_format.first_line_indent = Cm(0.74)
    add_text(p, text, 11)
    return p


def add_heading(doc, text, level=1):
    p = doc.add_paragraph(style=f"Heading {level}")
    p.paragraph_format.space_before = Pt(12 if level == 1 else 8)
    p.paragraph_format.space_after = Pt(5)
    add_text(p, text, 15 if level == 1 else 12, True)
    return p


def add_script(doc, slide, aim, speech, cue=None):
    add_heading(doc, f"第 {slide} 页  {aim}")
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(5)
    add_text(p, "建议讲述时长：", 10, True)
    add_text(p, "约 40 至 60 秒", 10)
    add_body(doc, speech, True)
    if cue:
        p = doc.add_paragraph()
        p.paragraph_format.space_after = Pt(7)
        add_text(p, "展示动作：", 10, True, (31, 78, 121))
        add_text(p, cue, 10)


doc = Document()
sec = doc.sections[0]
sec.top_margin = Cm(2.1)
sec.bottom_margin = Cm(2.0)
sec.left_margin = Cm(2.2)
sec.right_margin = Cm(2.2)

styles = doc.styles
styles["Normal"].font.name = "SimHei"
styles["Normal"]._element.rPr.rFonts.set(qn("w:eastAsia"), "SimHei")
styles["Normal"].font.size = Pt(11)
for name in ("Title", "Heading 1", "Heading 2"):
    st = styles[name]
    st.font.name = "SimHei"
    st._element.rPr.rFonts.set(qn("w:eastAsia"), "SimHei")
    st.font.color.rgb = RGBColor(0, 0, 0)

title = doc.add_paragraph(style="Title")
title.alignment = WD_ALIGN_PARAGRAPH.CENTER
title.paragraph_format.space_after = Pt(12)
clear_paragraph_borders(title)
add_text(title, "赛题二 BitBlt 无开发板阶段汇报讲稿", 22, True)

sub = doc.add_paragraph()
sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
sub.paragraph_format.space_after = Pt(18)
add_text(sub, "配套 8 页技术汇报 PPT  使用时可替换姓名 班级 日期", 11, False, (80, 80, 80))

add_body(doc, "这份讲稿用于向老师说明：目前已经完成 BitBlt 二维图形加速器的核心设计、严格仿真和 Ti60F225 核心综合；由于尚未拿到开发板，DDR3 物理校准、HDMI 电气时序和实机显示不在本阶段验证范围内。", True)

add_heading(doc, "汇报前准备")
table = doc.add_table(rows=1, cols=2)
table.alignment = WD_TABLE_ALIGNMENT.CENTER
table.style = "Table Grid"
headers = ["项目", "准备情况"]
for i, text in enumerate(headers):
    c = table.rows[0].cells[i]
    shade(c, "1F4E79")
    border_cell(c)
    c.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
    p = c.paragraphs[0]
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    add_text(p, text, 10, True, (255, 255, 255))
rows = [
    ("PPT", "打开赛题二 BitBlt 无开发板阶段汇报.pptx"),
    ("Questa", "已运行完成后保留波形；建议打开 APB 配置与 DDR 握手放大图"),
    ("日志", "Transcript 中保留 ALL TESTS PASS"),
    ("展示原则", "说清已验证与待上板项，不把仿真表述成真实板卡结果"),
]
for idx, row in enumerate(rows):
    cells = table.add_row().cells
    for i, text in enumerate(row):
        shade(cells[i], "F3F7FB" if idx % 2 == 0 else "FFFFFF")
        border_cell(cells[i])
        cells[i].vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
        p = cells[i].paragraphs[0]
        p.paragraph_format.space_after = Pt(2)
        add_text(p, text, 10)

add_script(doc, "1", "封面和结论", "老师好，我汇报的是易灵思赛题二的无开发板阶段成果。我的方向是 RISC-V 控制加 BitBlt 二维图形加速器。目前并不宣称已经完成实机显示，但核心硬件、寄存器接口和内存访问流程已经完成严格仿真，并且核心已完成 Ti60F225 的综合。今天主要说明我已经证明了什么，以及拿到板后怎样继续。")

add_script(doc, "2", "任务目标", "赛题的基础目标可以拆成三件事：第一是把指定矩形区域填成一种 RGB565 颜色；第二是把一块图像从源地址复制到目标地址；第三是用双缓冲让显示和绘制分开。第一版我优先实现填色、图块复制和双缓冲，不把透明色、Alpha 混合和突发传输优化混进核心验证。这样先保证基础功能可靠，再扩展性能和效果。")

add_script(doc, "3", "系统架构", "这张图是整个数据流。软件侧的 RISC-V 通过 APB 写 BitBlt 寄存器，告诉硬件源地址、目标地址、宽高、颜色和操作类型。BitBlt 收到启动命令后，通过 ready valid 内存接口读写帧缓冲。拿到开发板后，这个接口会接到 AXI 和官方 DDR 控制器，HDMI 再从当前显示帧缓冲取像素。当前已经验证到 BitBlt 和抽象内存接口；AXI DDR HDMI 的物理板级部分列为下一阶段。")

add_script(doc, "4", "工程组成和软件分工", "工程中 rtl 文件夹是硬件 Verilog，核心文件是 bitblt.v。tb 文件夹是仿真测试台，它会模拟 APB 控制端和 DDR，并自动比较结果。sw 文件夹是 RISC-V 的 C 驱动，负责把参数写到寄存器。sim 文件夹用于 Questa 仿真，efinity 文件夹保留综合结果。实际分工是：我在 Efinity 中把 Verilog 综合到 Ti60F225，在 RISC-V IDE 中编译 C 驱动，在 Questa 中验证硬件行为和波形。")

add_script(doc, "5", "寄存器和关键变量", "软件并不直接控制每一个像素，而是写一组寄存器。比如目标地址、宽高、颜色写完后，再向 CTRL 寄存器写启动命令。硬件用 busy 表示正在工作，用 done 表示命令完成。波形中 apb_paddr 表示正在写哪个寄存器，apb_pwdata 是写入的值。比如地址 0018 对应宽高，001c 对应颜色，0000 是启动控制寄存器。这样的接口能让后续 RISC-V 软件和硬件职责清楚分开。")

add_script(doc, "6", "自动验证方法", "仿真不是只看画面像不像。测试台里有一份软件参考答案，也就是 golden reference。每执行一条填色或复制命令，测试台都把硬件写入的像素逐个和参考答案比较。内存端还会随机插入零到七个时钟的等待，模拟 DDR 不一定立刻响应的现实情况。同时检查在等待期间地址、读写方向和数据是否保持稳定。如果任何一个像素或协议不对，errors 或 protocol errors 就会增加，测试会失败。")

add_script(doc, "7", "测试结果和波形证据", "这是实际运行结果。仿真覆盖了红色矩形填色、非重叠复制、两种重叠复制、带 DDR 等待的填色和复制、零尺寸保护，以及双缓冲显示地址切换。最终显示 ALL TESTS PASS，errors 为零，协议错误也为零，并完成 1809 次有效内存握手，总仿真时间是 93.340 微秒。核心综合结果是 692 个 LUT4、408 个触发器和 4 个 DSP48。这说明核心规模足够小，适合继续集成。", "切到 Questa：先指 APB 波形的 apb_paddr 和 apb_pwdata；再指 busy 或 done；最后指 mem_valid 和 mem_ready 的连续握手，以及 errors 等于 0。")

add_script(doc, "8", "完成度和上板路线", "目前我能证明的是：核心算法、软硬件寄存器接口、内存访问协议和 FPGA 核心综合都已经通过。尚不能证明的是 DDR3 的物理校准、HDMI 电气时序以及真实屏幕显示，这些必须等板子到手后验收。下一步是把 BitBlt 接到官方 SoC 的 APB，从单像素 ready valid 接口写一个 AXI DDR 适配器，再连接官方 HDMI 例程。双缓冲切换会放在 HDMI 的垂直消隐期，避免画面撕裂。这样现有核心和驱动不需要推倒重写。")

add_heading(doc, "波形演示时只讲这条链")
add_body(doc, "APB 配置：apb psel、apb penable、apb pwrite 出现有效阶段；apb paddr 和 apb pwdata 依次写入参数。启动：busy reg 变为 1。访问内存：mem valid 和 mem ready 同时为 1 时完成一次读写，mem write 区分读和写。结束：busy reg 回到 0，done reg 置位，errors 和 protocol errors 保持 0。", True)

add_heading(doc, "老师可能追问的问题")
questions = [
    ("这是不是已经上板成功？", "不是。当前是核心 POC 的严格仿真和核心综合。DDR3 校准、HDMI 输出和整板时序必须在拿到板子后验收。"),
    ("RISC V 的 C 程序是否真的跑起来了？", "当前驱动已经按严格参数编译成功；Questa 测试台用等价的 APB 写事务模拟软件发出的配置。下一阶段把 C 驱动加载到最终 SoC，再做系统级联调。"),
    ("为什么需要随机 DDR 等待？", "真实 DDR 和 AXI 不是每个时钟都立刻回应。随机等待能检查 BitBlt 在等待时是否稳定保持请求，不会丢像素或改地址。"),
    ("现在最关键的风险是什么？", "不是核心算法，而是板级接口集成：DDR 适配器的字节选通和地址换算、HDMI 时钟域以及垂直消隐期的双缓冲切换。"),
]
for q, a in questions:
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(3)
    add_text(p, "问：", 10, True)
    add_text(p, q, 10)
    p = doc.add_paragraph()
    p.paragraph_format.left_indent = Cm(0.7)
    p.paragraph_format.space_after = Pt(6)
    add_text(p, "答：", 10, True, (31, 78, 121))
    add_text(p, a, 10)

footer = sec.footer.paragraphs[0]
footer.alignment = WD_ALIGN_PARAGRAPH.CENTER
add_text(footer, "赛题二 BitBlt 无开发板阶段讲稿", 8, False, (100, 100, 100))

doc.save(OUT)
print(OUT)
