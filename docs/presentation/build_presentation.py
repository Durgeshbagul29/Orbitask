"""
Project Chat (OrbiTask) — Enterprise Product Presentation Generator
Generates:
  1. Project_Chat_Enterprise_Presentation.pptx (29 slides, 16:9, editable, speaker notes, transitions)
  2. presentation.html (29-slide 16:9 editable HTML5 source)
  3. Project_Chat_Enterprise_Presentation.pdf (via Microsoft Edge headless print-to-pdf)
"""
import os
import subprocess
from pathlib import Path
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE
from pptx.oxml import parse_xml

BASE_DIR = Path(r"d:\Durgesh\Flutter_Projects\OrbiTask with Calls\docs\presentation")
ASSETS_DIR = BASE_DIR / "assets"
PPTX_PATH = BASE_DIR / "Project_Chat_Enterprise_Presentation.pptx"
HTML_PATH = BASE_DIR / "presentation.html"
PDF_PATH = BASE_DIR / "Project_Chat_Enterprise_Presentation.pdf"
EDGE_EXE = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"

# Enterprise Palette (aligned with AppColors: Royal Purple #6D5BD0, Electric Blue #2563EB, Navy #0F172A, Teal #0D9488)
NAVY = RGBColor(0x0F, 0x17, 0x2A)
NAVY_MID = RGBColor(0x1E, 0x29, 0x3B)
BLUE = RGBColor(0x25, 0x63, 0xEB)
PURPLE = RGBColor(0x6D, 0x5B, 0xD0)
TEAL = RGBColor(0x0D, 0x94, 0x88)
AMBER = RGBColor(0xD9, 0x77, 0x06)
RED = RGBColor(0xE1, 0x1D, 0x48)
GREEN = RGBColor(0x16, 0xA3, 0x4A)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)
BG_LIGHT = RGBColor(0xF8, 0xFA, 0xFC)
BORDER = RGBColor(0xE2, 0xE8, 0xF0)
TEXT_DARK = RGBColor(0x0F, 0x17, 0x2A)
TEXT_MUTED = RGBColor(0x47, 0x55, 0x69)
TEXT_LIGHT = RGBColor(0x94, 0xA3, 0xB8)

FONT_FAMILY = "Segoe UI"
TOTAL_SLIDES = 29

prs = Presentation()
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)
BLANK_LAYOUT = prs.slide_layouts[6]

html_slides = []


def add_fade_transition(slide):
    xml = '<p:transition xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" spd="med"><p:fade/></p:transition>'
    slide.element.append(parse_xml(xml))


def set_notes(slide, text: str):
    notes_slide = slide.notes_slide
    notes_slide.notes_text_frame.text = text


def add_bg(slide, color: RGBColor):
    bg = slide.background
    fill = bg.fill
    fill.solid()
    fill.fore_color.rgb = color


def add_header_footer(slide, section: str, title: str, subtitle: str, num: int, dark: bool = False):
    add_bg(slide, NAVY if dark else BG_LIGHT)
    # Top accent bar
    bar = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0), Inches(0), Inches(13.333), Inches(0.06))
    bar.fill.solid()
    bar.fill.fore_color.rgb = BLUE
    bar.line.fill.background()

    # Section pill
    pill = slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.6), Inches(0.28), Inches(2.5), Inches(0.30))
    pill.fill.solid()
    pill.fill.fore_color.rgb = RGBColor(0x1E, 0x3A, 0x8A) if dark else RGBColor(0xE0, 0xE7, 0xFF)
    pill.line.fill.background()
    tf_p = pill.text_frame
    tf_p.margin_left = tf_p.margin_right = Inches(0.1)
    tf_p.margin_top = tf_p.margin_bottom = Inches(0.02)
    p = tf_p.paragraphs[0]
    p.text = section.upper()
    p.font.name = FONT_FAMILY
    p.font.size = Pt(9.5)
    p.font.bold = True
    p.font.color.rgb = RGBColor(0x93, 0xC5, 0xFD) if dark else BLUE

    # Title
    tb = slide.shapes.add_textbox(Inches(0.6), Inches(0.62), Inches(12.1), Inches(0.55))
    tf = tb.text_frame
    tf.word_wrap = True
    tf.margin_left = tf.margin_top = tf.margin_right = tf.margin_bottom = 0
    p = tf.paragraphs[0]
    p.text = title
    p.font.name = FONT_FAMILY
    p.font.size = Pt(24)
    p.font.bold = True
    p.font.color.rgb = WHITE if dark else TEXT_DARK

    # Subtitle
    tb2 = slide.shapes.add_textbox(Inches(0.6), Inches(1.12), Inches(12.1), Inches(0.35))
    tf2 = tb2.text_frame
    tf2.word_wrap = True
    tf2.margin_left = tf2.margin_top = tf2.margin_right = tf2.margin_bottom = 0
    p2 = tf2.paragraphs[0]
    p2.text = subtitle
    p2.font.name = FONT_FAMILY
    p2.font.size = Pt(12.5)
    p2.font.color.rgb = TEXT_LIGHT if dark else TEXT_MUTED

    # Divider line
    line = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0.6), Inches(1.52), Inches(12.133), Inches(0.015))
    line.fill.solid()
    line.fill.fore_color.rgb = NAVY_MID if dark else BORDER
    line.line.fill.background()

    # Footer
    ft = slide.shapes.add_textbox(Inches(0.6), Inches(7.08), Inches(9.5), Inches(0.3))
    p_ft = ft.text_frame.paragraphs[0]
    p_ft.text = "Project Chat (OrbiTask)  |  Enterprise Collaboration & Project Management Platform"
    p_ft.font.name = FONT_FAMILY
    p_ft.font.size = Pt(9.5)
    p_ft.font.color.rgb = TEXT_LIGHT if dark else TEXT_MUTED

    pg = slide.shapes.add_textbox(Inches(11.5), Inches(7.08), Inches(1.233), Inches(0.3))
    p_pg = pg.text_frame.paragraphs[0]
    p_pg.alignment = PP_ALIGN.RIGHT
    p_pg.text = f"{num} / {TOTAL_SLIDES}"
    p_pg.font.name = FONT_FAMILY
    p_pg.font.size = Pt(9.5)
    p_pg.font.bold = True
    p_pg.font.color.rgb = TEXT_LIGHT if dark else TEXT_MUTED

    add_fade_transition(slide)


def add_card(slide, left, top, width, height, title, bullets, accent=BLUE, badge=None, badge_color=GREEN):
    card = slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(left), Inches(top), Inches(width), Inches(height))
    card.fill.solid()
    card.fill.fore_color.rgb = WHITE
    card.line.color.rgb = BORDER
    card.line.width = Pt(1)

    # Top accent strip
    strip = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(left + 0.08), Inches(top), Inches(width - 0.16), Inches(0.06))
    strip.fill.solid()
    strip.fill.fore_color.rgb = accent
    strip.line.fill.background()

    y_cur = top + 0.16
    if badge:
        b = slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(left + 0.2), Inches(y_cur), Inches(1.45), Inches(0.24))
        b.fill.solid()
        b.fill.fore_color.rgb = badge_color
        b.line.fill.background()
        bp = b.text_frame.paragraphs[0]
        bp.text = badge.upper()
        bp.alignment = PP_ALIGN.CENTER
        bp.font.name = FONT_FAMILY
        bp.font.size = Pt(8)
        bp.font.bold = True
        bp.font.color.rgb = WHITE
        y_cur += 0.30

    tb = slide.shapes.add_textbox(Inches(left + 0.2), Inches(y_cur), Inches(width - 0.4), Inches(height - (y_cur - top) - 0.12))
    tf = tb.text_frame
    tf.word_wrap = True
    tf.margin_left = tf.margin_right = tf.margin_top = tf.margin_bottom = 0

    p = tf.paragraphs[0]
    p.text = title
    p.font.name = FONT_FAMILY
    p.font.size = Pt(14)
    p.font.bold = True
    p.font.color.rgb = TEXT_DARK
    p.space_after = Pt(6)

    for b_text in bullets:
        bp = tf.add_paragraph()
        bp.text = f"•  {b_text}"
        bp.font.name = FONT_FAMILY
        bp.font.size = Pt(11)
        bp.font.color.rgb = TEXT_MUTED
        bp.space_after = Pt(4)


def add_table(slide, left, top, width, height, headers, rows, col_widths=None):
    tbl_shape = slide.shapes.add_table(len(rows) + 1, len(headers), Inches(left), Inches(top), Inches(width), Inches(height))
    tbl = tbl_shape.table
    if col_widths:
        for i, w in enumerate(col_widths):
            tbl.columns[i].width = Inches(w)

    for c_idx, h in enumerate(headers):
        cell = tbl.cell(0, c_idx)
        cell.fill.solid()
        cell.fill.fore_color.rgb = NAVY
        cell.vertical_anchor = MSO_ANCHOR.MIDDLE
        p = cell.text_frame.paragraphs[0]
        p.text = h
        p.font.name = FONT_FAMILY
        p.font.size = Pt(10.5)
        p.font.bold = True
        p.font.color.rgb = WHITE
        p.alignment = PP_ALIGN.CENTER if c_idx > 0 else PP_ALIGN.LEFT

    for r_idx, row in enumerate(rows):
        bg = WHITE if r_idx % 2 == 0 else RGBColor(0xF1, 0xF5, 0xF9)
        for c_idx, val in enumerate(row):
            cell = tbl.cell(r_idx + 1, c_idx)
            cell.fill.solid()
            cell.fill.fore_color.rgb = bg
            cell.vertical_anchor = MSO_ANCHOR.MIDDLE
            p = cell.text_frame.paragraphs[0]
            p.text = val
            p.font.name = FONT_FAMILY
            p.font.size = Pt(9.8)
            p.alignment = PP_ALIGN.CENTER if c_idx > 0 else PP_ALIGN.LEFT
            if val.startswith("✓"):
                p.font.color.rgb = GREEN
                p.font.bold = True
            elif val.startswith("✗"):
                p.font.color.rgb = RED
            elif val.startswith("◐"):
                p.font.color.rgb = AMBER
                p.font.bold = True
            else:
                p.font.color.rgb = TEXT_DARK


def register_html(num: int, section: str, title: str, subtitle: str, body_html: str, dark: bool = False):
    bg = "background:linear-gradient(135deg,#0f172a 0%,#1e293b 100%); color:#fff;" if dark else "background:#f8fafc; color:#0f172a;"
    hdr = "" if num in (1, 29) else f"""
    <div class="slide-header">
      <div class="sec-pill {'dark' if dark else ''}">{section}</div>
      <h1 class="{'dark' if dark else ''}">{title}</h1>
      <p class="sub {'dark' if dark else ''}">{subtitle}</p>
    </div>"""
    ftr = "" if num in (1, 29) else f"""
    <div class="slide-footer {'dark' if dark else ''}">
      <span>Project Chat (OrbiTask) &bull; Enterprise Collaboration &amp; Project Management Platform</span>
      <span>{num} / {TOTAL_SLIDES}</span>
    </div>"""
    html_slides.append(f"""
    <section class="slide" style="{bg}">
      <div class="top-accent"></div>
      {hdr}
      <div class="slide-body">{body_html}</div>
      {ftr}
    </section>""")


# ==============================================================================
# SLIDE 1: COVER PAGE
# ==============================================================================
s1 = prs.slides.add_slide(BLANK_LAYOUT)
add_bg(s1, NAVY)
add_fade_transition(s1)
# Decorative right panel
panel = s1.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(8.6), Inches(0.8), Inches(4.1), Inches(5.9))
panel.fill.solid()
panel.fill.fore_color.rgb = NAVY_MID
panel.line.color.rgb = BLUE
panel.line.width = Pt(1.5)
logo_path = str(ASSETS_DIR / "logo.png")
if os.path.exists(logo_path):
    s1.shapes.add_picture(logo_path, Inches(9.75), Inches(1.5), width=Inches(1.8))
    s1.shapes.add_picture(logo_path, Inches(0.8), Inches(0.8), width=Inches(0.65))

tb = s1.shapes.add_textbox(Inches(0.8), Inches(1.9), Inches(7.4), Inches(3.8))
tf = tb.text_frame
tf.word_wrap = True
p = tf.paragraphs[0]
p.text = "PROJECT CHAT"
p.font.name = FONT_FAMILY
p.font.size = Pt(46)
p.font.bold = True
p.font.color.rgb = WHITE

p2 = tf.add_paragraph()
p2.text = "Enterprise Collaboration & Project Management Platform"
p2.font.name = FONT_FAMILY
p2.font.size = Pt(22)
p2.font.bold = True
p2.font.color.rgb = RGBColor(0x93, 0xC5, 0xFD)
p2.space_before = Pt(8)

p3 = tf.add_paragraph()
p3.text = "Connect. Collaborate. Track. Deliver."
p3.font.name = FONT_FAMILY
p3.font.size = Pt(17)
p3.font.color.rgb = RGBColor(0x5E, 0xEA, 0xD4)
p3.space_before = Pt(16)

p4 = tf.add_paragraph()
p4.text = "Codebase-Verified Product & Technical Architecture Presentation  |  v1.0.0 (OrbiTask)"
p4.font.name = FONT_FAMILY
p4.font.size = Pt(11.5)
p4.font.color.rgb = TEXT_LIGHT
p4.space_before = Pt(28)

ptb = s1.shapes.add_textbox(Inches(8.9), Inches(3.6), Inches(3.5), Inches(2.5))
ptf = ptb.text_frame
ptf.word_wrap = True
for idx, (k, v) in enumerate([("10+ Modules", "Chat, Tasks, Files, Wiki, Issues"), ("Real-Time", "Pusher Channels + LiveKit SFU"), ("Governance", "Role-Based Access & Audit Logs")]):
    pp = ptf.paragraphs[0] if idx == 0 else ptf.add_paragraph()
    pp.text = f"{k} — {v}"
    pp.font.name = FONT_FAMILY
    pp.font.size = Pt(12)
    pp.font.color.rgb = WHITE
    pp.space_after = Pt(12)

set_notes(s1, "Welcome stakeholders. Today we present Project Chat (packaged as projectchat / OrbiTask v1.0.0), an enterprise collaboration and project management platform built in Flutter, integrating REST APIs, Pusher Channels real-time messaging, and LiveKit WebRTC video calling.")
register_html(1, "", "", "", """
<div style="display:flex; height:100%; align-items:center; justify-content:space-between; padding:0 60px;">
  <div style="max-width:660px;">
    <img src="assets/logo.png" style="width:68px; border-radius:14px; margin-bottom:24px;"/>
    <div style="font-size:56px; font-weight:900; letter-spacing:-1px; line-height:1.05;">PROJECT CHAT</div>
    <div style="font-size:24px; font-weight:700; color:#93c5fd; margin-top:12px;">Enterprise Collaboration &amp; Project Management Platform</div>
    <div style="font-size:20px; font-weight:600; color:#5eead4; margin-top:18px;">Connect. Collaborate. Track. Deliver.</div>
    <div style="font-size:13px; color:#94a3b8; margin-top:36px;">Codebase-Verified Product &amp; Technical Architecture Presentation &bull; OrbiTask v1.0.0</div>
  </div>
  <div style="width:360px; background:#1e293b; border:1.5px solid #2563eb; border-radius:20px; padding:34px; text-align:center;">
    <img src="assets/logo.png" style="width:140px; border-radius:24px; margin-bottom:24px;"/>
    <div style="text-align:left; font-size:13.5px; line-height:1.9; color:#e2e8f0;">
      <div><b style="color:#38bdf8;">10+ Modules:</b> Chat, Tasks, Files, Wiki, Issues</div>
      <div><b style="color:#a78bfa;">Real-Time:</b> Pusher Channels + LiveKit SFU</div>
      <div><b style="color:#5eead4;">Governance:</b> RBAC Roles &amp; Audit Logs</div>
    </div>
  </div>
</div>
""", dark=True)


# ==============================================================================
# SLIDE 2: EXECUTIVE SUMMARY
# ==============================================================================
s2 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s2, "Section A • Product Introduction", "Executive Summary", "Unifying team communication, task execution, documentation, and live video in one mobile-first platform.", 2)
cards_s2 = [
    ("What is Project Chat?", ["Cross-platform Flutter app (OrbiTask / projectchat v1.0.0)", "Combines project chat, direct messaging, tasks, files, issues, wiki & LiveKit video calls", "Powered by REST API v1, Pusher Channels & LiveKit SFU"], BLUE),
    ("Business Problem Solved", ["Eliminates fragmented conversations across chat & email", "Converts ad-hoc chat messages directly into tracked tasks", "Centralizes project files, bug reports, and documentation"], PURPLE),
    ("Who Will Use It?", ["Administrators: User governance, RBAC & audit logs", "Managers: Project setup, member allocation & KPI tracking", "Employees: Execution, chat, time logs & video meetings"], TEAL),
    ("Value Delivered", ["Single source of truth per project (Chat + Tasks + Wiki)", "Faster decision-to-execution via in-chat polls & task conversion", "Live visibility into deadlines, progress % & on-time rate"], NAVY),
]
for i, (t, b, col) in enumerate(cards_s2):
    add_card(s2, 0.6 + (i % 2) * 6.2, 1.75 + (i // 2) * 2.55, 5.9, 2.35, t, b, accent=col)
set_notes(s2, "Executive Summary: Project Chat (OrbiTask) unifies messaging, project tracking, knowledge base, and LiveKit video calls into a single Flutter application.")
register_html(2, "Section A &bull; Product Introduction", "Executive Summary", "Unifying team communication, task execution, documentation, and live video in one mobile-first platform.", """
<div class="grid-2">
  <div class="ecard b-blue"><h3>What is Project Chat?</h3><ul><li>Cross-platform Flutter app (OrbiTask / projectchat v1.0.0)</li><li>Combines project chat, DMs, tasks, files, issues, wiki &amp; LiveKit video calls</li><li>Powered by REST API v1, Pusher Channels &amp; LiveKit SFU</li></ul></div>
  <div class="ecard b-purple"><h3>Business Problem Solved</h3><ul><li>Eliminates fragmented conversations across chat &amp; email</li><li>Converts ad-hoc chat messages directly into tracked tasks</li><li>Centralizes project files, bug reports, and documentation</li></ul></div>
  <div class="ecard b-teal"><h3>Who Will Use It?</h3><ul><li><b>Administrators:</b> User governance, RBAC &amp; audit logs</li><li><b>Managers:</b> Project setup, member allocation &amp; KPI tracking</li><li><b>Employees:</b> Execution, chat, time logs &amp; video meetings</li></ul></div>
  <div class="ecard b-navy"><h3>Value Delivered</h3><ul><li>Single source of truth per project (Chat + Tasks + Wiki)</li><li>Faster decision-to-execution via polls &amp; message-to-task</li><li>Live visibility into deadlines, progress % &amp; on-time rate</li></ul></div>
</div>""")


# ==============================================================================
# SLIDE 3: VISION & MISSION
# ==============================================================================
s3 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s3, "Section A • Product Introduction", "Vision, Mission & Long-Term Objective", "Guiding principles behind Project Chat's unified collaboration architecture.", 3)
add_card(s3, 0.6, 1.85, 3.85, 4.7, "Product Vision", ["Become the unified operating system for project teams where every conversation seamlessly drives measurable delivery.", "Bridge the gap between real-time communication and structured project execution."], BLUE, "Vision", BLUE)
add_card(s3, 4.74, 1.85, 3.85, 4.7, "Product Mission", ["Empower organizations to connect, collaborate, track, and deliver from a single, fast, cross-platform workspace.", "Eliminate tool sprawl by integrating chat, Kanban tasks, issues, wiki, files, and LiveKit video calls."], PURPLE, "Mission", PURPLE)
add_card(s3, 8.88, 1.85, 3.85, 4.7, "Long-Term Objective", ["Scale from agile team collaboration to full enterprise readiness with push notifications, granular RBAC, analytics, and web portal.", "Deliver predictable project outcomes with full auditability."], TEAL, "Objective", TEAL)
set_notes(s3, "Our vision is a unified workspace where conversations convert directly into completed deliverables.")
register_html(3, "Section A &bull; Product Introduction", "Vision, Mission &amp; Long-Term Objective", "Guiding principles behind Project Chat's unified collaboration architecture.", """
<div class="grid-3">
  <div class="ecard b-blue"><span class="tag t-blue">Vision</span><h3>Product Vision</h3><p>Become the unified operating system for project teams where every conversation seamlessly drives measurable delivery—bridging real-time communication and structured execution.</p></div>
  <div class="ecard b-purple"><span class="tag t-purple">Mission</span><h3>Product Mission</h3><p>Empower organizations to connect, collaborate, track, and deliver from one fast, cross-platform workspace integrating chat, Kanban tasks, issues, wiki, files, and LiveKit video calls.</p></div>
  <div class="ecard b-teal"><span class="tag t-teal">Objective</span><h3>Long-Term Objective</h3><p>Scale into full enterprise readiness with FCM push notifications, granular RBAC enforcement, executive analytics, and dedicated web &amp; calendar integrations.</p></div>
</div>""")


# ==============================================================================
# SLIDE 4: BUSINESS CHALLENGES
# ==============================================================================
s4 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s4, "Section A • Product Introduction", "Workplace Collaboration Challenges", "Why modern teams struggle when communication and project tracking live in separate silos.", 4)
challenges = [
    ("1. Scattered Communication", ["Teams switch between chat apps, email, and call links", "Critical context is lost across disconnected threads"], RED),
    ("2. Unorganized Discussions", ["Decisions buried in generic group chats", "No link between a discussion and project deliverables"], AMBER),
    ("3. Lack of Task Ownership", ["Action items agreed in chat are never assigned", "Unclear accountability across team members"], BLUE),
    ("4. Missed Deadlines", ["No unified view of tasks due this week or overdue", "Delayed visibility into blocked work and bugs"], PURPLE),
    ("5. Poor Progress Visibility", ["Managers lack real-time KPIs and on-time rates", "Manual status meetings waste productive hours"], TEAL),
    ("6. Distributed Files", ["Documents scattered across drives and chat attachments", "Hard to locate project specs, media, and wiki docs"], NAVY),
]
for i, (t, b, col) in enumerate(challenges):
    add_card(s4, 0.6 + (i % 3) * 4.12, 1.75 + (i // 3) * 2.55, 3.88, 2.35, t, b, accent=col)
set_notes(s4, "These six workplace challenges are the exact pain points Project Chat was engineered to solve.")
register_html(4, "Section A &bull; Product Introduction", "Workplace Collaboration Challenges", "Why modern teams struggle when communication and project tracking live in separate silos.", """
<div class="grid-3">
  <div class="ecard b-red"><h3>1. Scattered Communication</h3><ul><li>Teams switch between chat, email, and call links</li><li>Critical context is lost across disconnected threads</li></ul></div>
  <div class="ecard b-amber"><h3>2. Unorganized Discussions</h3><ul><li>Decisions buried in generic group chats</li><li>No link between discussion and deliverables</li></ul></div>
  <div class="ecard b-blue"><h3>3. Lack of Task Ownership</h3><ul><li>Action items agreed in chat go unassigned</li><li>Unclear accountability across team members</li></ul></div>
  <div class="ecard b-purple"><h3>4. Missed Deadlines</h3><ul><li>No unified view of upcoming or overdue tasks</li><li>Delayed visibility into blocked work and bugs</li></ul></div>
  <div class="ecard b-teal"><h3>5. Poor Progress Visibility</h3><ul><li>Managers lack real-time KPIs &amp; on-time rates</li><li>Manual status meetings waste productive hours</li></ul></div>
  <div class="ecard b-navy"><h3>6. Distributed Files</h3><ul><li>Documents scattered across drives &amp; attachments</li><li>Hard to locate specs, media, and wiki docs</li></ul></div>
</div>""")


# ==============================================================================
# SLIDE 5: OUR SOLUTION
# ==============================================================================
s5 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s5, "Section A • Product Introduction", "Our Solution: One Unified Workspace", "Project Chat connects every conversation, task, file, bug, wiki page, and video call to its project.", 5)
sols = [
    ("Project-Centric Channels", ["Dedicated presence-project.{id} chat per project", "Direct 1-on-1 messaging, @mentions, polls & voice notes"], BLUE, "Implemented", GREEN),
    ("Chat-to-Task Conversion", ["Convert any chat message into a tracked task in 1 tap", "Full Kanban & List views with subtasks and time logs"], PURPLE, "Implemented", GREEN),
    ("Centralized Files & Wiki", ["Categorized project files (Docs, Images, Audio, Video, ZIP)", "Markdown Project Wiki with nested trees & revision history"], TEAL, "Implemented", GREEN),
    ("Integrated LiveKit Video", ["Instant & scheduled project video meetings with screen share", "In-call chat, reactions, participant controls & lobby"], NAVY, "Implemented", GREEN),
]
for i, (t, b, col, bg_t, bg_c) in enumerate(sols):
    add_card(s5, 0.6 + (i % 2) * 6.2, 1.75 + (i // 2) * 2.55, 5.9, 2.35, t, b, accent=col, badge=bg_t, badge_color=bg_c)
set_notes(s5, "Instead of stitching 5 separate SaaS tools, Project Chat unifies communication, tasks, files, wiki, and LiveKit calls under one project-first model.")
register_html(5, "Section A &bull; Product Introduction", "Our Solution: One Unified Workspace", "Project Chat connects every conversation, task, file, bug, wiki page, and video call to its project.", """
<div class="grid-2">
  <div class="ecard b-blue"><span class="tag t-green">Implemented</span><h3>Project-Centric Channels</h3><ul><li>Dedicated <code>presence-project.{id}</code> chat per project</li><li>Direct 1-on-1 messaging, @mentions, polls &amp; voice notes</li></ul></div>
  <div class="ecard b-purple"><span class="tag t-green">Implemented</span><h3>Chat-to-Task Conversion</h3><ul><li>Convert any chat message into a tracked task in 1 tap</li><li>Full Kanban &amp; List views with subtasks and time logs</li></ul></div>
  <div class="ecard b-teal"><span class="tag t-green">Implemented</span><h3>Centralized Files &amp; Wiki</h3><ul><li>Categorized project files (Docs, Images, Audio, Video, ZIP)</li><li>Markdown Project Wiki with nested trees &amp; revision history</li></ul></div>
  <div class="ecard b-navy"><span class="tag t-green">Implemented</span><h3>Integrated LiveKit Video</h3><ul><li>Instant &amp; scheduled project video meetings with screen share</li><li>In-call chat, reactions, participant controls &amp; lobby</li></ul></div>
</div>""")


# ==============================================================================
# SLIDE 6: COMPLETE PRODUCT OVERVIEW (DIAGRAM 1)
# ==============================================================================
s6 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s6, "Section B • Product Modules", "Complete Product Overview", "10+ verified functional modules discovered in the Project Chat (OrbiTask) codebase.", 6)
s6.shapes.add_picture(str(ASSETS_DIR / "diag_01_modules.png"), Inches(0.6), Inches(1.68), width=Inches(12.133))
set_notes(s6, "This diagram maps all 10 major modules verified in lib/features/, clearly marking Admin & Alerts as having partial UI-level RBAC enforcement.")
register_html(6, "Section B &bull; Product Modules", "Complete Product Overview", "10+ verified functional modules discovered in the Project Chat (OrbiTask) codebase.", """
<div class="img-wrap"><img src="assets/diag_01_modules.png" style="max-height:510px; border-radius:12px;"/></div>""")


# ==============================================================================
# SLIDE 7: APPLICATION NAVIGATION & DASHBOARD
# ==============================================================================
s7 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s7, "Section B • Product Modules", "Application Navigation & Dashboard", "Role-adaptive RootShell navigation and live executive KPIs (UI Mockup derived from source code).", 7)
s7.shapes.add_picture(str(ASSETS_DIR / "ui_01_dashboard.png"), Inches(0.75), Inches(1.72), height=Inches(5.1))
add_card(s7, 4.2, 1.75, 8.5, 2.35, "Role-Adaptive RootShell (lib/app/root_shell.dart)", [
    "Admin & Manager (5 Tabs): Home (Dashboard), Projects, Tasks, Files, Issues",
    "Employee (4 Tabs): Projects, Tasks, Files, Issues (streamlined execution view)",
    "Persistent Top Bar: Global Search (GlobalSearchDelegate), Notifications badge & Profile menu",
], BLUE, "Implemented", GREEN)
add_card(s7, 4.2, 4.30, 8.5, 2.45, "Live DashboardScreen (GET /api/v1/dashboard)", [
    "KPI Cards: Active Projects, Open Tasks, Tasks Due This Week, On-Time Rate (%)",
    "Visualizations: Task Status Breakdown donut chart & Upcoming Deadlines list",
    "Quick Access: Recent Activity feed & direct jump to Projects / Profile / Wiki Hub",
], PURPLE, "UI Mockup (No Raw Screenshots)", AMBER)
set_notes(s7, "Note: Since no raw screenshots exist in the repository, the phone preview on the left is a high-fidelity UI mockup derived directly from DashboardScreen and RootShell.")
register_html(7, "Section B &bull; Product Modules", "Application Navigation &amp; Dashboard", "Role-adaptive RootShell navigation and live executive KPIs (UI Mockup derived from source code).", """
<div class="split-left-img">
  <img src="assets/ui_01_dashboard.png" style="height:500px; border-radius:14px;"/>
  <div class="stack">
    <div class="ecard b-blue"><span class="tag t-green">Implemented</span><h3>Role-Adaptive RootShell</h3><ul><li><b>Admin &amp; Manager (5 Tabs):</b> Home, Projects, Tasks, Files, Issues</li><li><b>Employee (4 Tabs):</b> Projects, Tasks, Files, Issues</li><li><b>Top Bar:</b> GlobalSearchDelegate, Notifications unread badge &amp; Profile</li></ul></div>
    <div class="ecard b-purple"><span class="tag t-amber">UI Mockup (From Source)</span><h3>Live DashboardScreen</h3><ul><li><b>KPI Cards:</b> Active Projects, Open Tasks, Due This Week, On-Time Rate</li><li><b>Charts &amp; Feeds:</b> Task Status Donut, Upcoming Deadlines &amp; Activity</li></ul></div>
  </div>
</div>""")


# ==============================================================================
# SLIDE 8: USER AUTHENTICATION
# ==============================================================================
s8 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s8, "Section B • Product Modules", "User Authentication & Session Lifecycle", "Instant AuthGate routing, Bearer token persistence, invite onboarding, and global 401 protection.", 8)
add_card(s8, 0.6, 1.75, 5.9, 2.45, "Startup & Login Flow (Implemented)", [
    "ConnectivityGate wraps app; shows NoInternetScreen when offline",
    "AuthGate routes immediately via GetStorage (no splash delay)",
    "POST /auth/login -> GET /auth/me syncs role & permissions",
    "Forgot Password flow via POST /auth/forgot-password",
], BLUE, "Implemented", GREEN)
add_card(s8, 6.8, 1.75, 5.9, 2.45, "Session & Logout Governance (Implemented)", [
    "SessionManager + AuthStorage persist Bearer token & UserModel",
    "Global 401 Interceptor clears session & resets GlobalCallListenerService",
    "POST /auth/logout & /auth/logout-all terminate active sessions",
    "ProfileScreen provides Settings, Appearance, Password & Wiki Hub",
], TEAL, "Implemented", GREEN)
add_card(s8, 0.6, 4.45, 12.1, 2.25, "Onboarding & Registration Status (Important Distinction)", [
    "Enterprise Invite Onboarding (Implemented): Admins send invitations via TeamInvitationsScreen (/admin/invitations); users accept via /auth/invitations/{token}.",
    "Self-Registration (RegisterScreen — Mock/Legacy): RegisterScreen exists in lib/features/auth/screens/register_screen.dart using local GetStorage mock state and is NOT wired to a backend /auth/register endpoint.",
], AMBER, "Partial / Mock Note", AMBER)
set_notes(s8, "Be transparent with stakeholders: Login, Forgot Password, /auth/me sync, Logout, and Admin Invitations are fully wired to REST API v1. RegisterScreen is local mock code.")
register_html(8, "Section B &bull; Product Modules", "User Authentication &amp; Session Lifecycle", "Instant AuthGate routing, Bearer token persistence, invite onboarding, and global 401 protection.", """
<div class="grid-2" style="margin-bottom:14px;">
  <div class="ecard b-blue"><span class="tag t-green">Implemented</span><h3>Startup &amp; Login Flow</h3><ul><li><code>ConnectivityGate</code> guards offline state</li><li><code>AuthGate</code> routes via GetStorage without splash delay</li><li><code>POST /auth/login</code> &rarr; <code>GET /auth/me</code> syncs role &amp; permissions</li><li><code>POST /auth/forgot-password</code> recovery flow</li></ul></div>
  <div class="ecard b-teal"><span class="tag t-green">Implemented</span><h3>Session &amp; Logout Governance</h3><ul><li><code>SessionManager</code> persists Bearer token &amp; <code>UserModel</code></li><li>Global <code>401</code> interceptor clears session &amp; resets call listener</li><li><code>POST /auth/logout</code> &amp; <code>/auth/logout-all</code></li><li><code>ProfileScreen</code>: Appearance, Password &amp; Workspace menu</li></ul></div>
</div>
<div class="ecard b-amber"><span class="tag t-amber">Codebase Verification Note</span><h3>Onboarding &amp; Registration</h3><ul><li><b>Implemented:</b> Admin-driven <code>TeamInvitationsScreen</code> (<code>/admin/invitations</code> &amp; <code>/auth/invitations/{token}</code>).</li><li><b>Mock/Unwired:</b> <code>RegisterScreen</code> uses local GetStorage mock logic and is not connected to a backend signup endpoint.</li></ul></div>""")


# ==============================================================================
# SLIDE 9: USER ROLES OVERVIEW (DIAGRAM 2)
# ==============================================================================
s9 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s9, "Section C • User Roles & Permissions", "User Roles Overview & Hierarchy", "Three core workspace roles defined in AppState, ApiUserRole, and AdminConsole.", 9)
s9.shapes.add_picture(str(ASSETS_DIR / "diag_02_roles_hierarchy.png"), Inches(0.85), Inches(1.70), width=Inches(11.6))
set_notes(s9, "Note that ApiUserRole also defines a 'client' constant in app_constants.dart, while RootShell and AppState actively govern Admin, Manager, and Employee.")
register_html(9, "Section C &bull; User Roles &amp; Permissions", "User Roles Overview &amp; Hierarchy", "Three core workspace roles defined in AppState, ApiUserRole, and AdminConsole.", """
<div class="img-wrap"><img src="assets/diag_02_roles_hierarchy.png" style="max-height:500px; border-radius:12px;"/></div>""")


# ==============================================================================
# SLIDE 10: ROLE-BASED ACCESS CONTROL MATRIX (DIAGRAM 3)
# ==============================================================================
s10 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s10, "Section C • User Roles & Permissions", "Role-Based Access Control (RBAC) Matrix", "Verified against RootShell, GroupsScreen, ProjectDetailsScreen, TasksScreen, and AdminConsole.", 10)
rbac_headers = ["Capability", "Admin", "Manager", "Employee", "Codebase Verification"]
rbac_rows = [
    ["Create Project", "✓ Yes", "✓ Yes", "✗ No", "isManagerPlus in groups_screen.dart"],
    ["Manage / Delete Project", "✓ Delete + Edit", "◐ Edit Only", "✗ No", "_isAdminUser() required for Delete"],
    ["Create Project Group (Chat)", "✓ Auto / Project", "✓ Auto / Project", "✗ No", "Provisioned with Project creation"],
    ["Add / Remove Members", "✓ Yes", "✓ Yes", "✗ No", "_canManageMembers() in project_details"],
    ["Send Messages & Files", "✓ Yes", "✓ Yes", "✓ Yes", "ChatScreen, DmChatScreen, FilesScreen"],
    ["Create & Assign Tasks", "✓ Yes", "✓ Yes", "✗ UI Gated", "isManagerPlus in tasks_screen.dart"],
    ["Update Task Status", "✓ Yes", "✓ Yes", "✓ Yes", "PATCH /tasks/{id}/status"],
    ["View Project Progress", "✓ Full + KPIs", "✓ Full + KPIs", "◐ Assigned", "Dashboard (Admin/Mgr) & ProjectDetails"],
    ["Manage Users & Roles", "✓ Yes", "✗ No", "✗ No", "AdminConsoleScreen (Admin-only)"],
]
add_table(s10, 0.6, 1.72, 12.133, 4.45, rbac_headers, rbac_rows, col_widths=[2.7, 1.5, 1.5, 1.5, 4.933])

note_box = s10.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.6), Inches(6.30), Inches(12.133), Inches(0.60))
note_box.fill.solid()
note_box.fill.fore_color.rgb = RGBColor(0xFE, 0xF3, 0xC7)
note_box.line.color.rgb = AMBER
p_n = note_box.text_frame.paragraphs[0]
p_n.text = "Implementation Note: Backend supports dynamic Roles & Permission Catalog (/admin/roles, /admin/permissions), and SessionManager caches permissions[], but Flutter UI currently enforces most gates via role checks (isAdmin / isManagerPlus) rather than granular per-permission strings."
p_n.font.name = FONT_FAMILY
p_n.font.size = Pt(10)
p_n.font.color.rgb = RGBColor(0x92, 0x40, 0x0E)
set_notes(s10, "This permission matrix is 100% grounded in the Flutter source code. Granular UI permission string enforcement is a key Phase 2 enhancement.")
register_html(10, "Section C &bull; User Roles &amp; Permissions", "Role-Based Access Control (RBAC) Matrix", "Verified against RootShell, GroupsScreen, ProjectDetailsScreen, TasksScreen, and AdminConsole.", """
<table class="etable">
  <thead><tr><th>Capability</th><th>Admin</th><th>Manager</th><th>Employee</th><th>Codebase Verification</th></tr></thead>
  <tbody>
    <tr><td>Create Project</td><td class="ok">&#10003; Yes</td><td class="ok">&#10003; Yes</td><td class="no">&#10007; No</td><td><code>isManagerPlus</code> in groups_screen.dart</td></tr>
    <tr><td>Manage / Delete Project</td><td class="ok">&#10003; Delete + Edit</td><td class="part">&#9680; Edit Only</td><td class="no">&#10007; No</td><td><code>_isAdminUser()</code> required for Delete</td></tr>
    <tr><td>Create Project Group</td><td class="ok">&#10003; Auto</td><td class="ok">&#10003; Auto</td><td class="no">&#10007; No</td><td>Auto-provisioned per Project</td></tr>
    <tr><td>Add / Remove Members</td><td class="ok">&#10003; Yes</td><td class="ok">&#10003; Yes</td><td class="no">&#10007; No</td><td><code>_canManageMembers()</code> in project_details</td></tr>
    <tr><td>Send Messages &amp; Files</td><td class="ok">&#10003; Yes</td><td class="ok">&#10003; Yes</td><td class="ok">&#10003; Yes</td><td>ChatScreen, DmChatScreen, FilesScreen</td></tr>
    <tr><td>Create &amp; Assign Tasks</td><td class="ok">&#10003; Yes</td><td class="ok">&#10003; Yes</td><td class="no">&#10007; UI Gated</td><td><code>isManagerPlus</code> in tasks_screen.dart</td></tr>
    <tr><td>Update Task Status</td><td class="ok">&#10003; Yes</td><td class="ok">&#10003; Yes</td><td class="ok">&#10003; Yes</td><td><code>PATCH /tasks/{id}/status</code></td></tr>
    <tr><td>View Project Progress</td><td class="ok">&#10003; Full + KPIs</td><td class="ok">&#10003; Full + KPIs</td><td class="part">&#9680; Assigned</td><td>Dashboard (Admin/Mgr) &amp; ProjectDetails</td></tr>
    <tr><td>Manage Users &amp; Roles</td><td class="ok">&#10003; Yes</td><td class="no">&#10007; No</td><td class="no">&#10007; No</td><td>AdminConsoleScreen (Admin-only)</td></tr>
  </tbody>
</table>
<div class="note-amber"><b>Implementation Note:</b> Backend supports dynamic Roles &amp; Permission Catalog (<code>/admin/roles</code>, <code>/admin/permissions</code>), while Flutter UI currently gates most actions via role checks (<code>isAdmin</code> / <code>isManagerPlus</code>).</div>""")


# ==============================================================================
# SLIDE 11: PROJECT LIFECYCLE WORKFLOW (DIAGRAM 4)
# ==============================================================================
s11 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s11, "Section D • Business Workflows", "End-to-End Project Lifecycle Workflow", "Connected 9-stage delivery pipeline from project inception to completion.", 11)
s11.shapes.add_picture(str(ASSETS_DIR / "diag_04_project_lifecycle.png"), Inches(0.6), Inches(1.75), width=Inches(12.133))
set_notes(s11, "Walk through all 9 stages: Project Creation -> Assign Members -> Group Channel -> Team Comms -> Task Creation -> Assignment -> Work in Progress -> Review -> Completion.")
register_html(11, "Section D &bull; Business Workflows", "End-to-End Project Lifecycle Workflow", "Connected 9-stage delivery pipeline from project inception to completion.", """
<div class="img-wrap"><img src="assets/diag_04_project_lifecycle.png" style="max-height:500px; border-radius:12px;"/></div>""")


# ==============================================================================
# SLIDE 12: PROJECT MANAGEMENT WORKFLOW
# ==============================================================================
s12 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s12, "Section D • Business Workflows", "Project Management Workflow", "Structured project catalog, 6-tab ProjectDetailsScreen, member allocation, and progress tracking.", 12)
add_card(s12, 0.6, 1.75, 5.9, 2.4, "Project Creation & Metadata", [
    "CreateProjectScreen (Admin / Manager via isManagerPlus)",
    "Captures name, description, status, deadline & theme color",
    "Filterable catalog in GroupsScreen (Active / Completed / All)",
], BLUE, "Implemented", GREEN)
add_card(s12, 6.8, 1.75, 5.9, 2.4, "ProjectDetailsScreen (SliverAppBar + Tabs)", [
    "Members Tab: Search, add (available-members) & remove members",
    "Overview Tab: Progress %, deadlines, tasks/messages counts",
    "Integrated Tabs: Tasks, Files, Wiki & Video Meetings",
], PURPLE, "Implemented", GREEN)
add_card(s12, 0.6, 4.35, 12.1, 2.4, "Progress Monitoring & Governance", [
    "Real-time progress updates via PATCH /projects/{id}/progress and Dashboard KPI aggregation.",
    "Project read receipts (POST /projects/{id}/read) and Admin-only safe project deletion with confirmation dialog.",
], TEAL, "Implemented", GREEN)
set_notes(s12, "ProjectDetailsScreen acts as the command center for each project, unifying members, overview, tasks, files, wiki, and meetings.")
register_html(12, "Section D &bull; Business Workflows", "Project Management Workflow", "Structured project catalog, 6-tab ProjectDetailsScreen, member allocation, and progress tracking.", """
<div class="grid-2" style="margin-bottom:14px;">
  <div class="ecard b-blue"><span class="tag t-green">Implemented</span><h3>Project Creation &amp; Metadata</h3><ul><li><code>CreateProjectScreen</code> (Admin / Manager)</li><li>Captures name, description, status, deadline &amp; color</li><li>Filterable catalog in <code>GroupsScreen</code></li></ul></div>
  <div class="ecard b-purple"><span class="tag t-green">Implemented</span><h3>ProjectDetailsScreen Tabs</h3><ul><li><b>Members:</b> Search, add &amp; remove members</li><li><b>Overview:</b> Progress %, deadlines &amp; counts</li><li><b>Integrated:</b> Tasks, Files, Wiki &amp; Meetings</li></ul></div>
</div>
<div class="ecard b-teal"><span class="tag t-green">Implemented</span><h3>Progress Monitoring &amp; Governance</h3><ul><li>Progress updates via <code>PATCH /projects/{id}/progress</code> and Dashboard KPI aggregation</li><li>Project read receipts and Admin-only safe project deletion</li></ul></div>""")


# ==============================================================================
# SLIDE 13: GROUP CHAT WORKFLOW
# ==============================================================================
s13 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s13, "Section D • Business Workflows", "Group Chat & Direct Messaging Workflow", "Rich project-based messaging with voice notes, polls, reactions, and @mentions (UI Mockup).", 13)
s13.shapes.add_picture(str(ASSETS_DIR / "ui_04_chat.png"), Inches(0.75), Inches(1.72), height=Inches(5.1))
add_card(s13, 4.2, 1.75, 8.5, 2.4, "Project Group Chat (ChatScreen)", [
    "Subscribes to presence-project.{id} for live online member count",
    "Rich Media: Voice notes (record + just_audio), images, videos & files",
    "Collaboration: @mentions, emoji reactions, pin, edit, delete & in-chat polls",
], BLUE, "Implemented", GREEN)
add_card(s13, 4.2, 4.35, 8.5, 2.4, "Direct Messaging (DmChatScreen) & Actionability", [
    "1-on-1 DM conversations (/dm/conversations, /dm/{userId}) with search & polls",
    "1-Tap Convert Message to Task (POST /messages/{id}/convert-task)",
    "Unread tracking via /messages/read & /dm/{userId}/read",
], PURPLE, "UI Mockup (From Source)", AMBER)
set_notes(s13, "ChatScreen turns unstructured team chat into structured action using polls, @mentions, voice notes, and 1-tap message-to-task conversion.")
register_html(13, "Section D &bull; Business Workflows", "Group Chat &amp; Direct Messaging Workflow", "Rich project-based messaging with voice notes, polls, reactions, and @mentions (UI Mockup).", """
<div class="split-left-img">
  <img src="assets/ui_04_chat.png" style="height:500px; border-radius:14px;"/>
  <div class="stack">
    <div class="ecard b-blue"><span class="tag t-green">Implemented</span><h3>Project Group Chat (ChatScreen)</h3><ul><li>Subscribes to <code>presence-project.{id}</code> for live online count</li><li><b>Rich Media:</b> Voice notes (<code>record</code> + <code>just_audio</code>), images, videos &amp; files</li><li><b>Collaboration:</b> @mentions, reactions, pin, edit, delete &amp; polls</li></ul></div>
    <div class="ecard b-purple"><span class="tag t-amber">UI Mockup (From Source)</span><h3>Direct Messaging &amp; Actionability</h3><ul><li>1-on-1 DM conversations with history search &amp; polls</li><li><b>1-Tap Convert Message to Task:</b> <code>POST /messages/{id}/convert-task</code></li></ul></div>
  </div>
</div>""")


# ==============================================================================
# SLIDE 14: TASK MANAGEMENT WORKFLOW (DIAGRAM 5)
# ==============================================================================
s14 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s14, "Section D • Business Workflows", "Task Management Workflow", "From chat discussion to completed deliverable with Kanban, List, Subtasks, and Time Logging.", 14)
s14.shapes.add_picture(str(ASSETS_DIR / "diag_05_task_workflow.png"), Inches(0.6), Inches(1.68), width=Inches(12.133))
s14.shapes.add_picture(str(ASSETS_DIR / "ui_05_tasks.png"), Inches(0.75), Inches(3.85), height=Inches(3.05))
add_card(s14, 2.7, 3.88, 10.0, 2.95, "Verified Task Capabilities (TasksScreen, TaskDetailsScreen & CalendarScreen)", [
    "Dual Views: Segmented List & Kanban Board with multi-criteria filter sheet (Project, Status, Priority)",
    "Task Details: Subtasks CRUD, threaded comments, labels, and time logging (POST /tasks/{id}/time)",
    "Bulk Operations: Multi-select bulk update & bulk delete (/tasks/bulk-update, /tasks/bulk-delete)",
    "Calendar Integration: Monthly grid projecting task deadlines alongside custom calendar events",
], TEAL, "Implemented", GREEN)
set_notes(s14, "Tasks support 5 statuses (todo, in_progress, review, completed, cancelled) and 5 priorities (low, medium, high, urgent, critical).")
register_html(14, "Section D &bull; Business Workflows", "Task Management Workflow", "From chat discussion to completed deliverable with Kanban, List, Subtasks, and Time Logging.", """
<img src="assets/diag_05_task_workflow.png" style="width:100%; max-height:190px; object-fit:contain; border-radius:10px; margin-bottom:10px;"/>
<div class="split-left-img" style="align-items:stretch;">
  <img src="assets/ui_05_tasks.png" style="height:295px; border-radius:12px;"/>
  <div class="ecard b-teal" style="flex:1;"><span class="tag t-green">Implemented</span><h3>Verified Task Capabilities</h3><ul><li><b>Dual Views:</b> List &amp; Kanban Board + multi-criteria filter sheet</li><li><b>Task Details:</b> Subtasks CRUD, comments, labels &amp; time logging (<code>/time</code>)</li><li><b>Bulk Actions:</b> Multi-select bulk update &amp; bulk delete</li><li><b>CalendarScreen:</b> Monthly grid projecting task deadlines + custom events</li></ul></div>
</div>""")


# ==============================================================================
# SLIDE 15: FILE & DOCUMENT MANAGEMENT
# ==============================================================================
s15 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s15, "Section D • Business Workflows", "File & Document Management", "Centralized project file repository with category filtering, native preview, and gallery export.", 15)
s15.shapes.add_picture(str(ASSETS_DIR / "ui_06_files.png"), Inches(0.75), Inches(1.72), height=Inches(5.1))
add_card(s15, 4.2, 1.75, 8.5, 2.4, "Supported Categories & Organization (FilesScreen)", [
    "6 Category Tabs: All Files, Documents, Images, Audio, Video, Archives",
    "Grid & List view toggle with live search and project-level filtering",
    "Tracks uploader, file size, MIME type, and source chat messageId",
], BLUE, "Implemented", GREEN)
add_card(s15, 4.2, 4.35, 8.5, 2.4, "Upload, Preview & Download Pipeline", [
    "Upload via file_picker (multipart/form-data POST /api/v1/files)",
    "In-app preview sheet (images, PDFs, text) + external open via open_filex",
    "Save images & videos directly to device gallery using gal",
], TEAL, "UI Mockup (From Source)", AMBER)
set_notes(s15, "FilesScreen organizes all project attachments and direct uploads into 6 clean categories with native preview and download support.")
register_html(15, "Section D &bull; Business Workflows", "File &amp; Document Management", "Centralized project file repository with category filtering, native preview, and gallery export.", """
<div class="split-left-img">
  <img src="assets/ui_06_files.png" style="height:500px; border-radius:14px;"/>
  <div class="stack">
    <div class="ecard b-blue"><span class="tag t-green">Implemented</span><h3>Supported Categories &amp; Organization</h3><ul><li><b>6 Tabs:</b> All Files, Documents, Images, Audio, Video, Archives</li><li>Grid &amp; List switcher with search and project filter</li><li>Tracks uploader, size, MIME type &amp; linked <code>messageId</code></li></ul></div>
    <div class="ecard b-teal"><span class="tag t-amber">UI Mockup (From Source)</span><h3>Upload, Preview &amp; Download</h3><ul><li>Upload via <code>file_picker</code> (<code>POST /api/v1/files</code>)</li><li>Preview sheet + native open via <code>open_filex</code></li><li>Save media to device gallery via <code>gal</code></li></ul></div>
  </div>
</div>""")


# ==============================================================================
# SLIDE 16: REAL-TIME COMMUNICATION (DIAGRAM 6)
# ==============================================================================
s16 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s16, "Section E • Communication & Collaboration", "Real-Time Communication Architecture", "Implemented Pusher Channels WebSocket layer vs. planned offline/background push infrastructure.", 16)
s16.shapes.add_picture(str(ASSETS_DIR / "diag_06_group_comm.png"), Inches(0.6), Inches(1.75), width=Inches(12.133))
set_notes(s16, "RealtimeChatService manages a single serialized Pusher connection (ap2 cluster) with X-Socket-ID echo suppression and graceful error 4301 handling for typing whispers.")
register_html(16, "Section E &bull; Communication &amp; Collaboration", "Real-Time Communication Architecture", "Implemented Pusher Channels WebSocket layer vs. planned offline/background push infrastructure.", """
<div class="img-wrap"><img src="assets/diag_06_group_comm.png" style="max-height:500px; border-radius:12px;"/></div>""")


# ==============================================================================
# SLIDE 17: VIDEO CALLING – LIVEKIT INTEGRATION (DIAGRAM 7)
# ==============================================================================
s17 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s17, "Section E • Communication & Collaboration", "Video Calling — LiveKit Integration", "Google Meet-style project video & audio calling powered by livekit_client and flutter_webrtc.", 17)
s17.shapes.add_picture(str(ASSETS_DIR / "ui_07_videocall.png"), Inches(0.65), Inches(1.72), height=Inches(5.1))
s17.shapes.add_picture(str(ASSETS_DIR / "diag_07_video_arch.png"), Inches(3.8), Inches(1.75), width=Inches(8.9))
add_card(s17, 3.8, 5.10, 8.9, 1.72, "Verified Capabilities & Known Scope", [
    "Implemented: 1-to-1 & Group Project Calls, MeetingLobbyScreen (mic/cam/audio route), 360p/540p/720p Simulcast, Screen Share (Android MediaProjection), In-Call Chat, Reactions, Host Kick, In-App Ringing (60s).",
    "Future Work: FCM push ringing for terminated apps, iOS CallKit / Android ConnectionService, and standalone non-project DM calls.",
], PURPLE)
set_notes(s17, "LiveKit integration is one of the strongest modules in the codebase, with full lobby, adaptive stream, dynacast, screen sharing, and in-app Pusher ringing. Background FCM ringing is planned.")
register_html(17, "Section E &bull; Communication &amp; Collaboration", "Video Calling — LiveKit Integration", "Google Meet-style project video &amp; audio calling powered by livekit_client and flutter_webrtc.", """
<div class="split-left-img">
  <img src="assets/ui_07_videocall.png" style="height:500px; border-radius:14px;"/>
  <div class="stack" style="flex:1;">
    <img src="assets/diag_07_video_arch.png" style="width:100%; max-height:310px; object-fit:contain; border-radius:10px;"/>
    <div class="ecard b-purple"><h3>Verified Capabilities &amp; Known Scope</h3><ul><li><b>Implemented:</b> 1-to-1 &amp; Group Project Calls, Lobby, 360p/540p/720p Simulcast, Screen Share, In-Call Chat, Reactions, Host Kick, In-App Ringing (60s).</li><li><b>Future Work:</b> FCM push ringing for terminated apps &amp; native CallKit / ConnectionService.</li></ul></div>
  </div>
</div>""")


# ==============================================================================
# SLIDE 18: NOTIFICATIONS & ALERTS
# ==============================================================================
s18 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s18, "Section E • Communication & Collaboration", "Notifications & Alerts", "In-app notification center, unread badges, and clear distinction from planned mobile push.", 18)
add_card(s18, 0.6, 1.75, 5.9, 4.8, "Implemented Notification Workflows", [
    "NotificationsController + NotificationsScreen with pagination",
    "Filter toggle: All Notifications vs. Unread Only",
    "Live unread badge counter in RootShell AppBar (/notifications/count)",
    "Mark single notification read or Mark All Read (/notifications/read-all)",
    "Covers project updates, task assignments, mentions & call alerts (in-app)",
], BLUE, "Implemented", GREEN)
add_card(s18, 6.8, 1.75, 5.9, 4.8, "Current Delivery vs. Planned Push", [
    "Current Mechanism: REST API fetch/refresh + active Pusher WebSocket events while app is running",
    "Verified Absence: No Firebase / FCM (firebase_messaging) or APNs push SDK in pubspec.yaml or lib/",
    "Planned Enhancement: Background & lock-screen push notifications for messages, deadlines & incoming calls",
], AMBER, "Gap & Roadmap Note", AMBER)
set_notes(s18, "Be completely transparent: in-app notifications and unread badges are implemented via REST + Pusher, while background FCM push notifications are planned.")
register_html(18, "Section E &bull; Communication &amp; Collaboration", "Notifications &amp; Alerts", "In-app notification center, unread badges, and clear distinction from planned mobile push.", """
<div class="grid-2">
  <div class="ecard b-blue"><span class="tag t-green">Implemented</span><h3>In-App Notification Workflows</h3><ul><li><code>NotificationsController</code> &amp; <code>NotificationsScreen</code> with pagination</li><li>All vs. Unread Only filter toggle</li><li>Live unread badge in <code>RootShell</code> (<code>/notifications/count</code>)</li><li>Mark single or all read (<code>/notifications/read-all</code>)</li></ul></div>
  <div class="ecard b-amber"><span class="tag t-amber">Gap &amp; Roadmap Note</span><h3>Current Delivery vs. Planned Push</h3><ul><li><b>Current:</b> REST API fetch + active Pusher WebSocket while app is open</li><li><b>Verified Absence:</b> No <code>firebase_messaging</code> / FCM SDK in codebase</li><li><b>Planned:</b> Background &amp; lock-screen push alerts for chat, tasks &amp; calls</li></ul></div>
</div>""")


# ==============================================================================
# SLIDE 19: TECHNOLOGY STACK
# ==============================================================================
s19 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s19, "Section F • Technical Architecture", "Technology Stack (Verified in pubspec.yaml)", "Actual frameworks, state management, networking, real-time, and media libraries used.", 19)
tech_cards = [
    ("UI & Core Framework", ["Flutter (Material Design 3)", "Dart SDK (>=3.0.0 <4.0.0)", "Custom Fonts: Outfit, Sora, Nunito, Roboto"], BLUE),
    ("State & Local Storage", ["Native ChangeNotifier / ValueNotifier", "InheritedNotifier (AppStateScope) — NO GetX", "get_storage (^2.1.1) for local preferences & cache"], PURPLE),
    ("Networking & Resilience", ["http (^1.6.0) + IOClient custom ApiClient", "connectivity_plus (^6.0.5) + ConnectivityGate", "device_info_plus (^13.2.0)"], TEAL),
    ("Real-Time & Video", ["pusher_channels_flutter (^2.2.1)", "livekit_client (^2.3.1+hotfix.1)", "flutter_webrtc (^0.12.12+hotfix.1) + flutter_background"], NAVY),
    ("Media, Audio & Files", ["record (^6.2.1) & just_audio (^0.10.4)", "video_player (^2.11.1) & flutter_markdown", "file_picker, open_filex, gal, permission_handler"], BLUE),
    ("Backend & External", ["REST API v1 (/api/v1/*, Sanctum-style Bearer)", "Pusher Channels (ap2 cluster)", "LiveKit SFU Server (Backend-issued JWT)"], GREEN),
]
for i, (t, b, col) in enumerate(tech_cards):
    add_card(s19, 0.6 + (i % 3) * 4.12, 1.75 + (i // 3) * 2.55, 3.88, 2.35, t, b, accent=col)
set_notes(s19, "Important verification: Project Chat does NOT use GetX for state management or routing; it uses native Flutter ChangeNotifier/InheritedNotifier and only uses get_storage for local persistence.")
register_html(19, "Section F &bull; Technical Architecture", "Technology Stack (Verified in pubspec.yaml)", "Actual frameworks, state management, networking, real-time, and media libraries used.", """
<div class="grid-3">
  <div class="ecard b-blue"><h3>UI &amp; Core Framework</h3><ul><li>Flutter (Material Design 3)</li><li>Dart SDK (<code>&gt;=3.0.0 &lt;4.0.0</code>)</li><li>Fonts: Outfit, Sora, Nunito, Roboto</li></ul></div>
  <div class="ecard b-purple"><h3>State &amp; Local Storage</h3><ul><li>Native <code>ChangeNotifier</code> / <code>ValueNotifier</code></li><li><code>AppStateScope</code> (<b>No GetX</b>)</li><li><code>get_storage</code> for local key-value cache</li></ul></div>
  <div class="ecard b-teal"><h3>Networking &amp; Resilience</h3><ul><li><code>http</code> + <code>IOClient</code> custom <code>ApiClient</code></li><li><code>connectivity_plus</code> + <code>ConnectivityGate</code></li><li><code>device_info_plus</code></li></ul></div>
  <div class="ecard b-navy"><h3>Real-Time &amp; Video</h3><ul><li><code>pusher_channels_flutter</code></li><li><code>livekit_client</code></li><li><code>flutter_webrtc</code> + <code>flutter_background</code></li></ul></div>
  <div class="ecard b-blue"><h3>Media, Audio &amp; Files</h3><ul><li><code>record</code> &amp; <code>just_audio</code></li><li><code>video_player</code> &amp; <code>flutter_markdown</code></li><li><code>file_picker</code>, <code>open_filex</code>, <code>gal</code></li></ul></div>
  <div class="ecard b-green"><h3>Backend &amp; External</h3><ul><li>REST API v1 (Bearer Auth)</li><li>Pusher Channels (<code>ap2</code>)</li><li>LiveKit SFU (Backend-issued JWT)</li></ul></div>
</div>""")


# ==============================================================================
# SLIDE 20: SYSTEM ARCHITECTURE (DIAGRAM 9)
# ==============================================================================
s20 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s20, "Section F • Technical Architecture", "Enterprise System Architecture", "End-to-end flow from Flutter Mobile App through API/Service layers to Backend, Pusher, and LiveKit.", 20)
s20.shapes.add_picture(str(ASSETS_DIR / "diag_09_system_api.png"), Inches(0.6), Inches(1.80), width=Inches(12.133))
set_notes(s20, "Backend database internals are server-managed behind REST API v1; we intentionally do not invent undocumented server infrastructure.")
register_html(20, "Section F &bull; Technical Architecture", "Enterprise System Architecture", "End-to-end flow from Flutter Mobile App through API/Service layers to Backend, Pusher, and LiveKit.", """
<div class="img-wrap"><img src="assets/diag_09_system_api.png" style="max-height:500px; border-radius:12px;"/></div>""")


# ==============================================================================
# SLIDE 21: APPLICATION ARCHITECTURE (DIAGRAM 8)
# ==============================================================================
s21 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s21, "Section F • Technical Architecture", "Flutter Application Architecture", "Feature-First directory layout and 4-layer separation of concerns in lib/.", 21)
s21.shapes.add_picture(str(ASSETS_DIR / "diag_08_flutter_arch.png"), Inches(0.6), Inches(1.75), width=Inches(12.133))
set_notes(s21, "Each feature module under lib/features/ encapsulates its own controllers/, models/, screens/, widgets/, and services/.")
register_html(21, "Section F &bull; Technical Architecture", "Flutter Application Architecture", "Feature-First directory layout and 4-layer separation of concerns in <code>lib/</code>.", """
<div class="img-wrap"><img src="assets/diag_08_flutter_arch.png" style="max-height:500px; border-radius:12px;"/></div>""")


# ==============================================================================
# SLIDE 22: DATA & API INTEGRATION
# ==============================================================================
s22 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s22, "Section F • Technical Architecture", "Data & REST API v1 Integration", "17 verified API domains in lib/core/config/api_endpoints.dart (no credentials exposed).", 22)
api_headers = ["API Domain", "Key Verified Endpoints (/api/v1/...)", "Purpose"]
api_rows = [
    ["1. Auth & Onboarding", "POST /auth/login, GET /auth/me, /auth/invitations/{token}, /auth/logout", "Authentication, role sync & invites"],
    ["2. Dashboard & Search", "GET /dashboard, GET /search?q=...", "KPI metrics & global search"],
    ["3. Projects & Members", "/projects, /projects/{id}/progress, /projects/{id}/members", "Project CRUD & team allocation"],
    ["4. Chat & Direct Msgs", "/projects/{id}/messages, /messages/{id}/convert-task, /dm/{userId}", "Group chat, DMs, polls & reactions"],
    ["5. Tasks & Calendar", "/tasks, /tasks/mine, /tasks/{id}/time, /tasks/bulk-update, /calendar", "Kanban/List tasks, time logs & events"],
    ["6. Files, Issues & Wiki", "/files, /issues, /projects/{id}/wiki, /wiki/{id}/revisions", "Documents, bug lifecycle & Markdown wiki"],
    ["7. Notifications & Admin", "/notifications, /admin/users, /admin/roles, /admin/activity-logs", "Alerts, RBAC governance & audit logs"],
    ["8. Video Calls", "/projects/{id}/calls, /calls/{id}/join, /calls/{id}/kick/{userId}", "LiveKit rooms, tokens & in-call chat"],
]
add_table(s22, 0.6, 1.72, 12.133, 5.05, api_headers, api_rows, col_widths=[2.4, 6.133, 3.6])
set_notes(s22, "All endpoints are centralized in ApiEndpoints and configured via --dart-define=DOMAIN. ApiClient handles 18s timeouts, transient retries, and socket recycling.")
register_html(22, "Section F &bull; Technical Architecture", "Data &amp; REST API v1 Integration", "17 verified API domains in <code>lib/core/config/api_endpoints.dart</code> (no credentials exposed).", """
<table class="etable">
  <thead><tr><th>API Domain</th><th>Key Verified Endpoints (<code>/api/v1/...</code>)</th><th>Purpose</th></tr></thead>
  <tbody>
    <tr><td>1. Auth &amp; Onboarding</td><td><code>/auth/login</code>, <code>/auth/me</code>, <code>/auth/invitations/{token}</code>, <code>/auth/logout</code></td><td>Authentication, role sync &amp; invites</td></tr>
    <tr><td>2. Dashboard &amp; Search</td><td><code>/dashboard</code>, <code>/search?q=...</code></td><td>KPI metrics &amp; global search</td></tr>
    <tr><td>3. Projects &amp; Members</td><td><code>/projects</code>, <code>/projects/{id}/progress</code>, <code>/projects/{id}/members</code></td><td>Project CRUD &amp; team allocation</td></tr>
    <tr><td>4. Chat &amp; Direct Msgs</td><td><code>/projects/{id}/messages</code>, <code>/messages/{id}/convert-task</code>, <code>/dm/{userId}</code></td><td>Group chat, DMs, polls &amp; reactions</td></tr>
    <tr><td>5. Tasks &amp; Calendar</td><td><code>/tasks</code>, <code>/tasks/mine</code>, <code>/tasks/{id}/time</code>, <code>/calendar</code></td><td>Kanban/List tasks, time logs &amp; events</td></tr>
    <tr><td>6. Files, Issues &amp; Wiki</td><td><code>/files</code>, <code>/issues</code>, <code>/projects/{id}/wiki</code></td><td>Documents, bugs &amp; Markdown wiki</td></tr>
    <tr><td>7. Notifications &amp; Admin</td><td><code>/notifications</code>, <code>/admin/users</code>, <code>/admin/roles</code>, <code>/admin/activity-logs</code></td><td>Alerts, RBAC governance &amp; audit logs</td></tr>
    <tr><td>8. Video Calls</td><td><code>/projects/{id}/calls</code>, <code>/calls/{id}/join</code>, <code>/calls/{id}/kick/{userId}</code></td><td>LiveKit rooms, tokens &amp; in-call chat</td></tr>
  </tbody>
</table>""")


# ==============================================================================
# SLIDE 23: SECURITY & ACCESS MANAGEMENT
# ==============================================================================
s23 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s23, "Section F • Technical Architecture", "Security & Access Management", "Verified client-side security controls vs. recommended enterprise hardening.", 23)
add_card(s23, 0.6, 1.75, 5.9, 4.9, "Implemented Security Measures", [
    "Bearer Token Authorization automatically injected by ApiClient",
    "Global 401 Session Guard wipes tokens & redirects to LoginScreen",
    "Pusher Private/Presence Auth via /api/broadcasting/auth",
    "Android network_security_config.xml for SSL/cleartext policy",
    "On-demand runtime permissions via permission_handler",
    "Admin Activity Logs (/admin/activity-logs) for audit visibility",
], BLUE, "Verified", GREEN)
add_card(s23, 6.8, 1.75, 5.9, 4.9, "Recommended Security Enhancements", [
    "Upgrade SecureStorage from GetStorage to hardware-backed flutter_secure_storage (Keychain / Keystore)",
    "Enforce granular per-permission string checks across all Flutter UI actions",
    "Add token refresh / rotation & optional biometric app lock",
    "Remove or wire legacy mock RegisterScreen to backend policy",
    "Do not claim SOC2/ISO/HIPAA certifications until audited",
], AMBER, "Recommended", AMBER)
set_notes(s23, "We explicitly avoid claiming unverified security certifications and highlight upgrading GetStorage token persistence to hardware-backed Keychain/Keystore.")
register_html(23, "Section F &bull; Technical Architecture", "Security &amp; Access Management", "Verified client-side security controls vs. recommended enterprise hardening.", """
<div class="grid-2">
  <div class="ecard b-blue"><span class="tag t-green">Verified Implemented</span><h3>Implemented Security Measures</h3><ul><li>Bearer Token Authorization injected by <code>ApiClient</code></li><li>Global <code>401</code> Guard wipes tokens &amp; resets call listener</li><li>Pusher Private/Presence Auth via <code>/api/broadcasting/auth</code></li><li>Android <code>network_security_config.xml</code> policy</li><li>Runtime permissions &amp; Admin Audit Logs</li></ul></div>
  <div class="ecard b-amber"><span class="tag t-amber">Recommended Hardening</span><h3>Recommended Improvements</h3><ul><li>Migrate token storage to hardware-backed Keychain / Keystore</li><li>Enforce granular per-permission checks across all UI actions</li><li>Add token refresh rotation &amp; biometric app lock</li><li>Retire or wire legacy mock <code>RegisterScreen</code></li></ul></div>
</div>""")


# ==============================================================================
# SLIDE 24: KEY BUSINESS BENEFITS
# ==============================================================================
s24 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s24, "Section G • Business Value & Roadmap", "Key Business Benefits", "Measurable operational impact for leadership, project managers, and delivery teams.", 24)
benefits = [
    ("Centralized Communication", ["Replaces scattered chat/email with project-bound channels & DMs", "Keeps context alongside tasks, files, and wiki"], BLUE),
    ("Clear Task Ownership", ["1-tap message-to-task conversion eliminates dropped action items", "Every task has explicit assignees, priority, and due date"], PURPLE),
    ("Project Visibility & KPIs", ["Managers track active projects, open tasks, and on-time % live", "Admin Console provides full user & audit log governance"], TEAL),
    ("Faster Collaboration", ["Built-in LiveKit video calls & screen share remove external links", "In-chat polls and @mentions accelerate team decisions"], NAVY),
]
for i, (t, b, col) in enumerate(benefits):
    add_card(s24, 0.6 + (i % 2) * 6.2, 1.75 + (i // 2) * 2.55, 5.9, 2.35, t, b, accent=col)
set_notes(s24, "Project Chat reduces context switching and gives leadership real-time delivery visibility.")
register_html(24, "Section G &bull; Business Value &amp; Roadmap", "Key Business Benefits", "Measurable operational impact for leadership, project managers, and delivery teams.", """
<div class="grid-2">
  <div class="ecard b-blue"><h3>Centralized Communication</h3><ul><li>Replaces scattered chat/email with project-bound channels &amp; DMs</li><li>Keeps context alongside tasks, files, and wiki</li></ul></div>
  <div class="ecard b-purple"><h3>Clear Task Ownership</h3><ul><li>1-tap message-to-task conversion eliminates dropped items</li><li>Explicit assignees, priority levels, and due dates</li></ul></div>
  <div class="ecard b-teal"><h3>Project Visibility &amp; KPIs</h3><ul><li>Live active projects, open tasks, and on-time % metrics</li><li>Admin Console provides user &amp; audit log governance</li></ul></div>
  <div class="ecard b-navy"><h3>Faster Collaboration</h3><ul><li>Built-in LiveKit video calls &amp; screen share</li><li>In-chat polls and @mentions accelerate decisions</li></ul></div>
</div>""")


# ==============================================================================
# SLIDE 25: COMPETITIVE POSITIONING
# ==============================================================================
s25 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s25, "Section G • Business Value & Roadmap", "Competitive Positioning", "Factual capability comparison against Slack, Microsoft Teams, and Google Workspace.", 25)
comp_headers = ["Capability", "Project Chat", "Slack", "Microsoft Teams", "Google Workspace"]
comp_rows = [
    ["Project Chat & DMs", "✓ Built-in", "✓ Core Strength", "✓ Core Strength", "✓ Google Chat"],
    ["Native Kanban & Task Mgmt", "✓ Built-in", "◐ Needs Apps/Lists", "◐ Planner Add-on", "◐ Basic Tasks"],
    ["Chat-to-Task Conversion", "✓ 1-Tap Native", "◐ Workflow/Apps", "◐ Manual/Power", "✗ Limited"],
    ["Project Wiki & Issue Tracker", "✓ Built-in", "◐ Canvas Only", "◐ SharePoint/Add-on", "◐ Docs/Sites"],
    ["Video Calls & Screen Share", "✓ LiveKit SFU", "✓ Huddles", "✓ Enterprise Meet", "✓ Google Meet"],
    ["Push & Background Ringing", "◐ Planned (FCM)", "✓ Mature", "✓ Mature", "✓ Mature"],
    ["Web & 3rd-Party Ecosystem", "◐ Planned", "✓ 2,600+ Apps", "✓ M365 Suite", "✓ Google Suite"],
]
add_table(s25, 0.6, 1.72, 12.133, 4.95, comp_headers, comp_rows, col_widths=[3.133, 2.25, 2.25, 2.25, 2.25])
set_notes(s25, "Honest positioning: Project Chat excels by natively uniting chat, Kanban tasks, issue tracking, wiki, and LiveKit calls in one lightweight app, whereas Slack/Teams/Workspace lead in mature push, web, and third-party app ecosystems.")
register_html(25, "Section G &bull; Business Value &amp; Roadmap", "Competitive Positioning", "Factual capability comparison against Slack, Microsoft Teams, and Google Workspace.", """
<table class="etable">
  <thead><tr><th>Capability</th><th>Project Chat</th><th>Slack</th><th>Microsoft Teams</th><th>Google Workspace</th></tr></thead>
  <tbody>
    <tr><td>Project Chat &amp; DMs</td><td class="ok">&#10003; Built-in</td><td class="ok">&#10003; Core</td><td class="ok">&#10003; Core</td><td class="ok">&#10003; Chat</td></tr>
    <tr><td>Native Kanban &amp; Tasks</td><td class="ok">&#10003; Built-in</td><td class="part">&#9680; Apps/Lists</td><td class="part">&#9680; Planner</td><td class="part">&#9680; Basic</td></tr>
    <tr><td>Chat-to-Task Conversion</td><td class="ok">&#10003; 1-Tap Native</td><td class="part">&#9680; Workflows</td><td class="part">&#9680; Manual</td><td class="no">&#10007; Limited</td></tr>
    <tr><td>Project Wiki &amp; Issues</td><td class="ok">&#10003; Built-in</td><td class="part">&#9680; Canvas</td><td class="part">&#9680; Add-ons</td><td class="part">&#9680; Docs</td></tr>
    <tr><td>Video &amp; Screen Share</td><td class="ok">&#10003; LiveKit SFU</td><td class="ok">&#10003; Huddles</td><td class="ok">&#10003; Enterprise</td><td class="ok">&#10003; Meet</td></tr>
    <tr><td>Push &amp; Bg Ringing</td><td class="part">&#9680; Planned (FCM)</td><td class="ok">&#10003; Mature</td><td class="ok">&#10003; Mature</td><td class="ok">&#10003; Mature</td></tr>
    <tr><td>Web &amp; App Ecosystem</td><td class="part">&#9680; Planned</td><td class="ok">&#10003; 2,600+</td><td class="ok">&#10003; M365</td><td class="ok">&#10003; Workspace</td></tr>
  </tbody>
</table>""")


# ==============================================================================
# SLIDE 26: FUTURE PRODUCT ROADMAP (DIAGRAM 10)
# ==============================================================================
s26 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s26, "Section G • Business Value & Roadmap", "Future Product Roadmap (Planned)", "Phased evolution from current v1.0.0 mobile foundation to full enterprise scale.", 26)
s26.shapes.add_picture(str(ASSETS_DIR / "diag_10_roadmap.png"), Inches(0.6), Inches(1.80), width=Inches(12.133))
set_notes(s26, "All four phases represent planned future work: Q1 FCM & CallKit, Q2 Security & Full RBAC, Q3 Analytics & Automation, Q4 Web Portal & External Integrations.")
register_html(26, "Section G &bull; Business Value &amp; Roadmap", "Future Product Roadmap (Planned)", "Phased evolution from current v1.0.0 mobile foundation to full enterprise scale.", """
<div class="img-wrap"><img src="assets/diag_10_roadmap.png" style="max-height:500px; border-radius:12px;"/></div>""")


# ==============================================================================
# SLIDE 27: SCALABILITY & ENTERPRISE READINESS
# ==============================================================================
s27 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s27, "Section G • Business Value & Roadmap", "Scalability & Enterprise Readiness", "Current client-side resilience vs. infrastructure requirements for large enterprise deployments.", 27)
add_card(s27, 0.6, 1.75, 5.9, 4.85, "Current Client Architecture Strengths", [
    "ApiClient transient retry + socket pool recycling under load",
    "Paginated APIs for messages, notifications, users & audit logs",
    "LiveKit AdaptiveStream, Dynacast & Simulcast (360p/540p/720p)",
    "Single shared Pusher WebSocket connection across all screens",
    "ConnectivityGate graceful offline/online state recovery",
], TEAL, "Verified Current", GREEN)
add_card(s27, 6.8, 1.75, 5.9, 4.85, "Enterprise Scaling Requirements (Future)", [
    "Multi-Organization / Multi-Tenant workspace isolation",
    "Object storage + CDN for high-volume file & media sharing",
    "Reliable background push (FCM/APNs) for large team alerts",
    "Local offline cache / SQLite sync for high message volumes",
    "Horizontally scaled Pusher/WebSocket & LiveKit SFU clusters",
], PURPLE, "Scale Roadmap", AMBER)
set_notes(s27, "Distinguish what the Flutter client already handles well (pagination, simulcast, socket recycling) from backend/infra scaling needs for multi-org enterprise rollouts.")
register_html(27, "Section G &bull; Business Value &amp; Roadmap", "Scalability &amp; Enterprise Readiness", "Current client-side resilience vs. infrastructure requirements for large enterprise deployments.", """
<div class="grid-2">
  <div class="ecard b-teal"><span class="tag t-green">Verified Current</span><h3>Current Client Strengths</h3><ul><li><code>ApiClient</code> transient retry &amp; socket pool recycling</li><li>Paginated endpoints for chat, alerts, users &amp; logs</li><li>LiveKit AdaptiveStream, Dynacast &amp; Simulcast</li><li>Single shared Pusher connection across screens</li></ul></div>
  <div class="ecard b-purple"><span class="tag t-amber">Scale Roadmap</span><h3>Enterprise Scaling Needs</h3><ul><li>Multi-tenant / multi-organization isolation</li><li>Object storage + CDN for high-volume files</li><li>Reliable FCM/APNs background push delivery</li><li>Offline local DB sync &amp; scaled LiveKit/WS clusters</li></ul></div>
</div>""")


# ==============================================================================
# SLIDE 28: PRODUCT SUMMARY
# ==============================================================================
s28 = prs.slides.add_slide(BLANK_LAYOUT)
add_header_footer(s28, "Section G • Business Value & Roadmap", "Product Summary", "Everything your teams need to move from initial discussion to verified delivery.", 28)
summary_cards = [
    ("1. One Unified Platform", ["10+ integrated modules in a single Flutter app", "Chat, DMs, Tasks, Calendar, Files, Issues, Wiki & Video Calls"], BLUE),
    ("2. Clear User Responsibilities", ["Role-adaptive navigation for Admin, Manager & Employee", "Dynamic RBAC governance & audit logging in Admin Console"], PURPLE),
    ("3. Connected Workflows", ["1-tap Chat-to-Task conversion & project-scoped rooms", "Real-time Pusher events + LiveKit SFU video collaboration"], TEAL),
    ("4. Clear Path to Scale", ["Honest foundation with transparent Phase 1–4 roadmap", "Ready for FCM push, granular RBAC & enterprise rollout"], NAVY),
]
for i, (t, b, col) in enumerate(summary_cards):
    add_card(s28, 0.6 + (i % 2) * 6.2, 1.75 + (i // 2) * 2.55, 5.9, 2.35, t, b, accent=col)
set_notes(s28, "Summarize the 4 pillars of Project Chat before moving to the closing slide.")
register_html(28, "Section G &bull; Business Value &amp; Roadmap", "Product Summary", "Everything your teams need to move from initial discussion to verified delivery.", """
<div class="grid-2">
  <div class="ecard b-blue"><h3>1. One Unified Platform</h3><ul><li>10+ integrated modules in a single Flutter app</li><li>Chat, DMs, Tasks, Calendar, Files, Issues, Wiki &amp; Calls</li></ul></div>
  <div class="ecard b-purple"><h3>2. Clear User Responsibilities</h3><ul><li>Role-adaptive navigation for Admin, Manager &amp; Employee</li><li>Dynamic RBAC governance &amp; audit logging</li></ul></div>
  <div class="ecard b-teal"><h3>3. Connected Workflows</h3><ul><li>1-tap Chat-to-Task conversion &amp; project-scoped rooms</li><li>Real-time Pusher events + LiveKit SFU video calls</li></ul></div>
  <div class="ecard b-navy"><h3>4. Clear Path to Scale</h3><ul><li>Transparent v1.0.0 foundation &amp; Phase 1–4 roadmap</li><li>Ready for FCM push, granular RBAC &amp; enterprise rollout</li></ul></div>
</div>""")


# ==============================================================================
# SLIDE 29: CLOSING SLIDE
# ==============================================================================
s29 = prs.slides.add_slide(BLANK_LAYOUT)
add_bg(s29, NAVY)
add_fade_transition(s29)
if os.path.exists(logo_path):
    s29.shapes.add_picture(logo_path, Inches(5.95), Inches(1.4), width=Inches(1.4))

tb29 = s29.shapes.add_textbox(Inches(1.2), Inches(3.1), Inches(10.933), Inches(2.8))
tf29 = tb29.text_frame
tf29.word_wrap = True
p = tf29.paragraphs[0]
p.alignment = PP_ALIGN.CENTER
p.text = "PROJECT CHAT"
p.font.name = FONT_FAMILY
p.font.size = Pt(44)
p.font.bold = True
p.font.color.rgb = WHITE

p2 = tf29.add_paragraph()
p2.alignment = PP_ALIGN.CENTER
p2.text = "“From Conversations to Completion.”"
p2.font.name = FONT_FAMILY
p2.font.size = Pt(24)
p2.font.bold = True
p2.font.color.rgb = RGBColor(0x93, 0xC5, 0xFD)
p2.space_before = Pt(12)

p3 = tf29.add_paragraph()
p3.alignment = PP_ALIGN.CENTER
p3.text = "Connect. Collaborate. Track. Deliver."
p3.font.name = FONT_FAMILY
p3.font.size = Pt(18)
p3.font.color.rgb = RGBColor(0x5E, 0xEA, 0xD4)
p3.space_before = Pt(14)

p4 = tf29.add_paragraph()
p4.alignment = PP_ALIGN.CENTER
p4.text = "Thank You  |  Questions & Technical Deep-Dive"
p4.font.name = FONT_FAMILY
p4.font.size = Pt(13)
p4.font.color.rgb = TEXT_LIGHT
p4.space_before = Pt(30)

set_notes(s29, "Thank you for your time. We welcome questions on architecture, roadmap priorities, and enterprise deployment.")
register_html(29, "", "", "", """
<div style="height:100%; display:flex; flex-direction:column; align-items:center; justify-content:center; text-align:center;">
  <img src="assets/logo.png" style="width:110px; border-radius:20px; margin-bottom:24px;"/>
  <div style="font-size:52px; font-weight:900; letter-spacing:-1px;">PROJECT CHAT</div>
  <div style="font-size:26px; font-weight:700; color:#93c5fd; margin-top:12px;">&ldquo;From Conversations to Completion.&rdquo;</div>
  <div style="font-size:20px; font-weight:600; color:#5eead4; margin-top:14px;">Connect. Collaborate. Track. Deliver.</div>
  <div style="font-size:14px; color:#94a3b8; margin-top:34px;">Thank You &bull; Questions &amp; Technical Deep-Dive</div>
</div>""", dark=True)

prs.save(str(PPTX_PATH))
print(f"Saved PPTX ({len(prs.slides)} slides): {PPTX_PATH}")

# Save HTML5 editable presentation
FULL_HTML = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8"/>
<title>Project Chat — Enterprise Product Presentation</title>
<style>
  @page {{ size: 13.333in 7.5in; margin: 0; }}
  * {{ box-sizing: border-box; margin: 0; padding: 0; }}
  body {{ font-family: 'Segoe UI', -apple-system, sans-serif; background: #0f172a; }}
  .slide {{
    width: 13.333in; height: 7.5in; position: relative; overflow: hidden;
    page-break-after: always; display: flex; flex-direction: column;
  }}
  .top-accent {{ height: 5px; background: linear-gradient(90deg, #2563eb, #6d5bd0, #0d9488); width: 100%; }}
  .slide-header {{ padding: 18px 44px 10px 44px; border-bottom: 1.5px solid #e2e8f0; }}
  .sec-pill {{ display:inline-block; background:#e0e7ff; color:#2563eb; font-size:10px; font-weight:800; padding:4px 12px; border-radius:999px; letter-spacing:0.5px; text-transform:uppercase; }}
  .sec-pill.dark {{ background:#1e3a8a; color:#93c5fd; }}
  .slide-header h1 {{ font-size:28px; font-weight:800; color:#0f172a; margin-top:6px; }}
  .slide-header h1.dark {{ color:#fff; }}
  .slide-header .sub {{ font-size:14px; color:#475569; margin-top:3px; }}
  .slide-header .sub.dark {{ color:#94a3b8; }}
  .slide-body {{ flex:1; padding: 18px 44px; display:flex; flex-direction:column; justify-content:center; }}
  .slide-footer {{ height:34px; padding:0 44px; display:flex; justify-content:space-between; align-items:center; font-size:11px; color:#64748b; border-top:1px solid #e2e8f0; }}
  .grid-2 {{ display:grid; grid-template-columns:1fr 1fr; gap:18px; }}
  .grid-3 {{ display:grid; grid-template-columns:repeat(3, 1fr); gap:18px; }}
  .ecard {{ background:#fff; border:1.5px solid #e2e8f0; border-radius:14px; padding:18px 20px; box-shadow:0 4px 16px rgba(15,23,42,0.05); }}
  .ecard h3 {{ font-size:16px; font-weight:800; color:#0f172a; margin:6px 0 8px 0; }}
  .ecard ul {{ padding-left:18px; font-size:13px; color:#334155; line-height:1.65; }}
  .ecard p {{ font-size:13.5px; color:#334155; line-height:1.65; }}
  .b-blue {{ border-top:5px solid #2563eb; }} .b-purple {{ border-top:5px solid #6d5bd0; }}
  .b-teal {{ border-top:5px solid #0d9488; }} .b-navy {{ border-top:5px solid #0f172a; }}
  .b-red {{ border-top:5px solid #e11d48; }} .b-amber {{ border-top:5px solid #d97706; }}
  .b-green {{ border-top:5px solid #16a34a; }}
  .tag {{ display:inline-block; font-size:10px; font-weight:800; padding:3px 9px; border-radius:999px; text-transform:uppercase; }}
  .t-green {{ background:#dcfce7; color:#166534; }} .t-amber {{ background:#fef3c7; color:#92400e; }}
  .t-blue {{ background:#dbeafe; color:#1e40af; }} .t-purple {{ background:#ede9fe; color:#5b21b6; }}
  .t-teal {{ background:#ccfbf1; color:#115e59; }}
  .img-wrap {{ display:flex; justify-content:center; align-items:center; height:100%; }}
  .img-wrap img {{ max-width:100%; box-shadow:0 8px 24px rgba(15,23,42,0.08); }}
  .split-left-img {{ display:flex; gap:26px; align-items:center; }}
  .stack {{ display:flex; flex-direction:column; gap:14px; flex:1; }}
  .etable {{ width:100%; border-collapse:collapse; background:#fff; border-radius:12px; overflow:hidden; box-shadow:0 4px 16px rgba(15,23,42,0.05); }}
  .etable th {{ background:#0f172a; color:#fff; padding:10px 14px; font-size:12.5px; text-align:left; }}
  .etable td {{ padding:9px 14px; font-size:12px; border-bottom:1px solid #e2e8f0; color:#0f172a; }}
  .etable tr:nth-child(even) td {{ background:#f8fafc; }}
  .ok {{ color:#16a34a; font-weight:700; }} .no {{ color:#e11d48; }} .part {{ color:#d97706; font-weight:700; }}
  .note-amber {{ margin-top:12px; background:#fef3c7; border:1px solid #f59e0b; color:#92400e; padding:10px 14px; border-radius:10px; font-size:11.5px; }}
  code {{ background:#f1f5f9; padding:1px 5px; border-radius:4px; font-size:11.5px; }}
  @media print {{ body {{ background:#fff; }} }}
</style>
</head>
<body>
{"".join(html_slides)}
</body>
</html>"""

HTML_PATH.write_text(FULL_HTML, encoding="utf-8")
print(f"Saved HTML5 source: {HTML_PATH}")

subprocess.run([
    EDGE_EXE,
    "--headless",
    "--disable-gpu",
    "--no-pdf-header-footer",
    f"--print-to-pdf={str(PDF_PATH)}",
    HTML_PATH.as_uri(),
], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
print(f"Saved PDF: {PDF_PATH}")
