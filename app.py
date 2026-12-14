import os
import hmac
from functools import wraps
from datetime import datetime, timezone

from flask import Flask, request, redirect, url_for, session, flash, render_template_string, abort
from flask_wtf.csrf import CSRFProtect
from supabase import create_client, Client

app = Flask(__name__)
app.config["SECRET_KEY"] = os.environ.get("SECRET_KEY", "CHANGE-ME-BEFORE-DEPLOY")
app.config["SESSION_COOKIE_HTTPONLY"] = True
app.config["SESSION_COOKIE_SAMESITE"] = "Lax"
app.config["SESSION_COOKIE_SECURE"] = os.environ.get("COOKIE_SECURE", "true").lower() == "true"
csrf = CSRFProtect(app)

SUPABASE_URL = os.environ.get("SUPABASE_URL", "")
SUPABASE_SERVICE_ROLE_KEY = os.environ.get("SUPABASE_SERVICE_ROLE_KEY", "")
if not SUPABASE_URL or not SUPABASE_SERVICE_ROLE_KEY:
    raise RuntimeError("Set SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY in your hosting environment.")
db: Client = create_client(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY)

KINDS = {
    "skill": "Skills",
    "project": "Projects",
    "achievement": "Achievements",
    "certificate": "Certifications",
}
DEFAULTS = {
    "name": "Muhammad Omer",
    "brand": "Muhammad Omer Tech Wala",
    "role": "Student • AI & Technology Enthusiast",
    "headline": "Ideas become possibilities.",
    "intro": "I'm Muhammad Omer, a student passionate about Artificial Intelligence, technology, coding, innovation, and learning new skills.",
    "about": "I enjoy exploring how technology works and discovering ways to turn ideas into useful projects. I'm learning step by step, building my skills, and sharing my journey along the way.",
    "ambition": "My goal is to keep learning, create meaningful technology, and use my skills to make a positive difference.",
    "location": "Pakistan",
    "email": "",
    "youtube": "https://www.youtube.com/@MuhammadOmerTechWala",
    "instagram": "https://www.instagram.com/muhammad_omer_2012/",
    "linkedin": "https://www.linkedin.com/in/muhammad-omer-tech-wala/",
    "facebook": "",
    "github": "",
    "availability": "Always learning and open to meaningful connections.",
    "meta_description": "The personal portfolio of Muhammad Omer, also known as Muhammad Omer Tech Wala.",
}

def get_settings():
    result = db.table("site_settings").select("data").eq("id", 1).limit(1).execute()
    saved = result.data[0]["data"] if result.data else {}
    return {**DEFAULTS, **(saved or {})}

def get_items(kind=None):
    query = db.table("portfolio_items").select("*").order("sort_order").order("created_at", desc=True)
    if kind:
        query = query.eq("kind", kind)
    return query.execute().data or []

def get_messages():
    return db.table("contact_messages").select("*").order("created_at", desc=True).execute().data or []

def admin_required(fn):
    @wraps(fn)
    def wrapped(*args, **kwargs):
        if not session.get("admin"):
            return redirect(url_for("login", next=request.path))
        return fn(*args, **kwargs)
    return wrapped

@app.context_processor
def globals_for_templates():
    try:
        return {"site": get_settings(), "logged_in": bool(session.get("admin"))}
    except Exception:
        return {"site": DEFAULTS, "logged_in": bool(session.get("admin"))}

BASE = r"""
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="description" content="{{ site.meta_description }}"><meta name="theme-color" content="#090d18">
<title>{% block title %}{{ site.name }} — Portfolio{% endblock %}</title>
<link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Space+Grotesk:wght@400;500;600;700&display=swap" rel="stylesheet">
<style>
:root{--bg:#090d18;--surface:#111827;--surface2:#172236;--text:#f3f5fb;--muted:#9aa6ba;--line:rgba(190,205,230,.14);--a:#a394ff;--b:#5de0c1;--header:rgba(9,13,24,.88)}
:root[data-theme=light]{--bg:#f5f6fa;--surface:#fff;--surface2:#edf0f7;--text:#151a2a;--muted:#647087;--line:rgba(35,49,75,.14);--a:#6554d9;--b:#087e70;--header:rgba(245,246,250,.9)}
*{box-sizing:border-box}html{scroll-behavior:smooth;scroll-padding-top:85px}body{margin:0;background:var(--bg);color:var(--text);font:15px/1.65 "DM Sans",sans-serif;overflow-x:hidden}a{color:inherit;text-decoration:none}button,input,textarea{font:inherit}.wrap{width:min(1100px,90%);margin:auto}.header{height:76px;position:sticky;top:0;z-index:10;background:var(--header);backdrop-filter:blur(16px);border-bottom:1px solid var(--line);display:flex;align-items:center;justify-content:space-between;padding:0 5%}.brand{font:700 14px "Space Grotesk";display:flex;align-items:center;gap:10px}.mark{width:36px;height:36px;border:1px solid var(--line);border-radius:11px;display:grid;place-items:center;color:var(--a)}nav{display:flex;gap:20px}nav a,.theme{font-size:11px;color:var(--muted)}nav a:hover,nav a.active{color:var(--text)}.theme,.menu{background:var(--surface);border:1px solid var(--line);border-radius:10px;color:var(--text);padding:8px 11px}.menu{display:none}.hero{min-height:650px;display:grid;grid-template-columns:1fr 1fr;align-items:center;gap:30px;position:relative}.eyebrow{font-size:10px;letter-spacing:2px;color:var(--b);font-weight:700}.hero h1{font:600 clamp(52px,7vw,84px)/1.04 "Space Grotesk";letter-spacing:-4px;margin:15px 0 24px}.grad{background:linear-gradient(100deg,var(--a),var(--b));background-clip:text;color:transparent}.muted{color:var(--muted)}.intro{max-width:490px;font-size:16px}.actions{display:flex;gap:12px;flex-wrap:wrap;margin-top:30px}.btn{padding:12px 18px;border:1px solid var(--line);border-radius:11px;font-size:12px;font-weight:700;display:inline-flex;gap:18px}.primary{background:var(--text);color:var(--bg)}.art{height:430px;display:grid;place-items:center;position:relative}.ring{position:absolute;width:350px;height:350px;border:1px solid var(--line);border-radius:50%;box-shadow:0 0 90px #8374ff20}.ring:after{content:"";position:absolute;inset:35px -55px;border:1px solid var(--line);border-radius:50%;transform:rotate(40deg)}.core{width:190px;height:190px;border-radius:50%;background:radial-gradient(circle at 35% 25%,#444078,#172236 75%);border:1px solid #a394ff66;display:grid;place-items:center;font:700 60px "Space Grotesk";z-index:1}.chip{position:absolute;background:var(--surface);border:1px solid var(--line);padding:10px 13px;border-radius:11px;font-size:11px;box-shadow:0 15px 40px #0003}.c1{top:45px;right:0}.c2{left:0;top:190px}.c3{right:0;bottom:55px}.section{padding:85px 0 35px}.section h2,.contact h2{font:600 clamp(36px,5vw,54px)/1.1 "Space Grotesk";letter-spacing:-2px;margin:8px 0 25px}.about{display:grid;grid-template-columns:1.2fr .8fr;gap:8%;padding:35px;border:1px solid var(--line);border-radius:20px;background:var(--surface)}.about .lead{font:500 24px/1.5 "Space Grotesk"}.pills,.tags{display:flex;flex-wrap:wrap;gap:8px}.pill,.tag{border:1px solid var(--line);background:var(--surface2);border-radius:30px;padding:6px 10px;font-size:10px;color:var(--muted)}.cards{display:grid;grid-template-columns:repeat(3,1fr);gap:14px}.card,.project,.cert{border:1px solid var(--line);border-radius:16px;background:var(--surface);overflow:hidden;padding:22px}.card h3,.project h3,.cert h3{font:600 19px "Space Grotesk";margin:12px 0 5px}.card p,.project p,.cert p{font-size:12px;color:var(--muted)}.index{font-size:10px;color:var(--b)}.projects{display:grid;grid-template-columns:repeat(2,1fr);gap:16px}.preview{height:190px;margin:-22px -22px 20px;background:var(--surface2);overflow:hidden;display:grid;place-items:center}.preview img{width:100%;height:100%;object-fit:cover}.preview b{font:700 85px "Space Grotesk";color:var(--a);opacity:.7}.project-meta{display:flex;justify-content:space-between;color:var(--b);font-size:9px;letter-spacing:1px}.project-links{display:flex;gap:18px;margin-top:15px;font-size:11px;color:var(--b)}.timeline{border-left:1px solid var(--line);margin-left:8px}.milestone{padding:0 0 28px 25px;position:relative}.milestone:before{content:"";position:absolute;left:-5px;top:6px;width:9px;height:9px;background:var(--a);border-radius:50%}.milestone small{color:var(--b)}.certs{display:grid;grid-template-columns:repeat(2,1fr);gap:12px}.cert{display:flex;gap:15px}.certicon{font-size:24px;color:var(--a)}.contact{display:grid;grid-template-columns:1fr .9fr;gap:10%;padding-bottom:100px}.form{background:var(--surface);border:1px solid var(--line);padding:25px;border-radius:16px}label{display:block;font-size:11px;color:var(--muted);margin-bottom:14px}input,textarea{display:block;width:100%;margin-top:6px;padding:12px;border:1px solid var(--line);border-radius:9px;background:var(--bg);color:var(--text)}textarea{resize:vertical}.form button{width:100%;cursor:pointer}.empty{border:1px dashed var(--line);padding:25px;border-radius:13px;color:var(--muted);font-size:12px}.footer{border-top:1px solid var(--line);padding:30px 5%;display:flex;justify-content:space-between;gap:20px;flex-wrap:wrap;color:var(--muted);font-size:11px}.flash{position:fixed;right:18px;top:90px;z-index:30;background:var(--surface2);border:1px solid var(--line);padding:12px 17px;border-radius:10px;font-size:12px}.adminlayout{min-height:100vh;display:grid;grid-template-columns:225px 1fr}.side{padding:22px 15px;border-right:1px solid var(--line);background:var(--surface);display:flex;flex-direction:column;gap:8px}.side a{padding:9px;border-radius:8px;color:var(--muted);font-size:12px}.side a:hover{background:var(--surface2);color:var(--text)}.adminmain{padding:35px;max-width:1100px;width:100%}.panel{background:var(--surface);border:1px solid var(--line);border-radius:15px;padding:22px;margin:15px 0}.row{padding:14px 0;border-bottom:1px solid var(--line);display:flex;gap:15px;align-items:center;justify-content:space-between}.row:last-child{border:0}.row p{font-size:11px;color:var(--muted)}.smallbtn{background:transparent;border:1px solid var(--line);border-radius:8px;padding:7px 10px;color:var(--text);font-size:11px}.adminform{max-width:720px}.adminform .btn{cursor:pointer}.login{max-width:420px;margin:10vh auto}.login .panel{padding:30px}.link{color:var(--b);font-size:11px}.flash-error{border-color:#c76a78}.footer a:hover,.link:hover{color:var(--text)}
@media(max-width:850px){nav{gap:10px}nav a{font-size:10px}.cards{grid-template-columns:repeat(2,1fr)}.hero{min-height:570px}.art{transform:scale(.85)}}
@media(max-width:650px){.header{height:68px}.menu{display:block;margin-left:auto;margin-right:8px}nav{display:none;position:absolute;top:67px;left:0;right:0;background:var(--surface);padding:15px 5%;grid-template-columns:repeat(2,1fr);border-bottom:1px solid var(--line)}nav.open{display:grid}nav a{padding:7px;font-size:12px}.hero{grid-template-columns:1fr;padding-top:65px;min-height:0}.hero h1{font-size:57px;letter-spacing:-3px}.art{height:320px;transform:scale(.78);margin:-15px -30px}.section{padding-top:65px}.about,.contact{grid-template-columns:1fr;gap:20px}.about{padding:22px}.about .lead{font-size:20px}.projects,.certs{grid-template-columns:1fr}.cards{grid-template-columns:1fr 1fr}.adminlayout{grid-template-columns:1fr}.side{display:grid;grid-template-columns:repeat(2,1fr);position:relative}.side .brand{grid-column:1/-1}.adminmain{padding:20px 14px}.row{align-items:flex-start;flex-wrap:wrap}.footer{display:grid}.footer>*{margin:0}}
@media(max-width:390px){.cards{grid-template-columns:1fr}.hero h1{font-size:49px}}
@media(prefers-reduced-motion:reduce){html{scroll-behavior:auto}}
</style></head><body>
{% with notices=get_flashed_messages(with_categories=true) %}{% for category,msg in notices %}<div class="flash">{{ msg }}</div>{% endfor %}{% endwith %}
{% block body %}{% endblock %}
<script>
(()=>{let root=document.documentElement;root.dataset.theme=localStorage.getItem("mo-theme")||"dark";document.querySelector(".theme")?.addEventListener("click",()=>{let v=root.dataset.theme==="light"?"dark":"light";root.dataset.theme=v;localStorage.setItem("mo-theme",v)});let menu=document.querySelector(".menu"),nav=document.querySelector("nav");menu?.addEventListener("click",()=>nav.classList.toggle("open"));nav?.querySelectorAll("a").forEach(a=>a.addEventListener("click",()=>nav.classList.remove("open")));let sections=document.querySelectorAll("main section[id]"),links=document.querySelectorAll("nav a");if("IntersectionObserver"in window){let ob=new IntersectionObserver(es=>es.forEach(e=>{if(e.isIntersecting)links.forEach(a=>a.classList.toggle("active",a.hash==="#"+e.target.id))}),{rootMargin:"-35% 0px -55%"});sections.forEach(s=>ob.observe(s))}})();
</script></body></html>
"""

HOME = r"""{% extends_base %}""" # unused marker
HOME_BODY = r"""
<header class="header"><a class="brand" href="#home"><span class="mark">MO</span>{{site.brand}}</a><button class="menu">☰</button><nav>{% for x in ['Home','About','Skills','Projects','Achievements','Certifications','Contact'] %}<a href="#{{x|lower}}">{{x}}</a>{% endfor %}</nav><button class="theme">◐</button></header>
<main>
<section class="hero wrap" id="home"><div><p class="eyebrow">✳ &nbsp;{{site.role}}</p><h1>{{site.headline}}</h1><p class="intro muted">{{site.intro}}</p><div class="actions"><a class="btn primary" href="#projects">Explore my work ↗</a><a class="btn" href="#contact">Get in touch</a></div><p class="muted" style="font-size:11px;margin-top:45px">— {{site.availability}}</p></div><div class="art"><div class="ring"></div><div class="core">MO</div><span class="chip c1">✳ Artificial Intelligence</span><span class="chip c2">⌘ Creative technology</span><span class="chip c3">↗ New ideas</span></div></section>
<section class="section wrap" id="about"><p class="eyebrow">01 / THE PERSON BEHIND THE WORK</p><h2>A little about <span class="grad">me.</span></h2><div class="about"><div class="lead">“ {{site.about}}</div><div><h3>What keeps me curious</h3><div class="pills">{% for p in ['Artificial Intelligence','Technology','Coding & building','Innovation','Learning new skills'] %}<span class="pill">{{p}}</span>{% endfor %}</div><p class="muted">{{site.ambition}}</p></div></div></section>
<section class="section wrap" id="skills"><p class="eyebrow">02 / THINGS I'M EXPLORING</p><h2>Skills & <span class="grad">interests.</span></h2>{% if groups.skill %}<div class="cards">{% for i in groups.skill %}<article class="card"><span class="index">{{"%02d"|format(loop.index)}}</span><h3>{{i.title}}</h3><p>{{i.description}}</p>{% if i.tags %}<div class="tags">{% for t in i.tags.split(',') %}<span class="tag">{{t.strip()}}</span>{% endfor %}</div>{% endif %}</article>{% endfor %}</div>{% else %}<div class="empty">Add your skills from the admin dashboard when ready.</div>{% endif %}</section>
<section class="section wrap" id="projects"><p class="eyebrow">03 / SELECTED EXPERIMENTS</p><h2>Things I've <span class="grad">made.</span></h2>{% if groups.project %}<div class="projects">{% for i in groups.project %}<article class="project"><div class="preview">{% if i.image_url %}<img src="{{i.image_url}}" alt="{{i.title}} preview" loading="lazy">{% else %}<b>{{i.title[:1]|upper}}</b>{% endif %}</div><div class="project-meta"><span>{{i.subtitle or 'PERSONAL PROJECT'}}</span><span>{{i.date_label}}</span></div><h3>{{i.title}}</h3><p>{{i.description}}</p>{% if i.tags %}<div class="tags">{% for t in i.tags.split(',') %}<span class="tag">{{t.strip()}}</span>{% endfor %}</div>{% endif %}<div class="project-links">{% if i.link %}<a href="{{i.link}}" target="_blank" rel="noopener">Live preview ↗</a>{% endif %}{% if i.source_link %}<a href="{{i.source_link}}" target="_blank" rel="noopener">Source code ↗</a>{% endif %}</div></article>{% endfor %}</div>{% else %}<div class="empty">Your projects will appear here after you add them in the dashboard.</div>{% endif %}</section>
<section class="section wrap" id="achievements"><p class="eyebrow">04 / MILESTONES</p><h2>Progress, not <span class="grad">perfection.</span></h2>{% if groups.achievement %}<div class="timeline">{% for i in groups.achievement %}<article class="milestone"><small>{{i.date_label or 'MILESTONE'}}</small><h3>{{i.title}}</h3><p class="muted">{{i.description}}</p></article>{% endfor %}</div>{% else %}<div class="empty">Add genuine milestones as they happen.</div>{% endif %}</section>
<section class="section wrap" id="certifications"><p class="eyebrow">05 / LEARNING RECORD</p><h2>Certificates & <span class="grad">learning.</span></h2>{% if groups.certificate %}<div class="certs">{% for i in groups.certificate %}<article class="cert"><span class="certicon">✳</span><div><small class="eyebrow">{{i.date_label}}</small><h3>{{i.title}}</h3><p>{{i.subtitle}}</p><p>{{i.description}}</p>{% if i.link %}<a class="link" href="{{i.link}}" target="_blank" rel="noopener">View / verify ↗</a>{% endif %}</div></article>{% endfor %}</div>{% else %}<div class="empty">Add certificates here when you have verified details to share.</div>{% endif %}</section>
<section class="section wrap contact" id="contact"><div><p class="eyebrow">06 / START A CONVERSATION</p><h2>Have an idea?<br><span class="grad">Let's connect.</span></h2><p class="muted">For thoughtful conversations, learning opportunities, or technology ideas, send me a message.</p>{% if site.email %}<p><a class="link" href="mailto:{{site.email}}">{{site.email}}</a></p>{% endif %}<p class="muted">{{site.location}}</p></div><form class="form" method="post" action="/contact"><input type="hidden" name="csrf_token" value="{{csrf_token()}}"><label>Your name<input name="name" required maxlength="120" placeholder="Your name"></label><label>Email address<input name="email" type="email" required maxlength="180" placeholder="you@example.com"></label><label>Your message<textarea name="message" required minlength="8" maxlength="5000" rows="5" placeholder="Tell me what's on your mind..."></textarea></label><button class="btn primary">Send message ↗</button></form></section>
</main><footer class="footer"><a class="brand" href="#home"><span class="mark">MO</span>{{site.brand}}</a><span>Built with curiosity by {{site.name}}.</span><span>{% for k in ['youtube','instagram','linkedin','github'] %}{% if site[k] %}<a class="link" href="{{site[k]}}" target="_blank">{{k|title}} &nbsp;</a>{% endif %}{% endfor %}<a class="link" href="/admin/login">Admin</a></span><small>© 2026 {{site.name}}. All rights reserved.</small></footer>
"""

ADMIN_BODY = r"""
<div class="adminlayout"><aside class="side"><a class="brand" href="/">MO &nbsp; Portfolio Admin</a><a href="/admin">Overview</a><a href="/admin/settings">Personal information</a>{% for k,v in kinds.items() %}<a href="/admin/items/{{k}}">{{v}}</a>{% endfor %}<a href="/admin/messages">Contact messages</a><a href="/">View website ↗</a><form method="post" action="/admin/logout"><input type="hidden" name="csrf_token" value="{{csrf_token()}}"><button class="smallbtn">Log out</button></form></aside><main class="adminmain">{% block admin %}{% endblock %}</main></div>
"""

def page(body, title="Muhammad Omer Portfolio"):
    return render_template_string(BASE.replace("{% block body %}{% endblock %}", body), title=title)

@app.route("/")
def home():
    items = get_items()
    groups = {k: [i for i in items if i["kind"] == k] for k in KINDS}
    body = HOME_BODY
    return page(body.replace("{{", "{{"), "Muhammad Omer | Portfolio") if False else render_template_string(
        BASE.replace("{% block body %}{% endblock %}", HOME_BODY), groups=groups, site=get_settings()
    )

@app.route("/contact", methods=["POST"])
def contact():
    name=request.form.get("name","").strip()
    email=request.form.get("email","").strip()
    message=request.form.get("message","").strip()
    if not name or not email or "@" not in email or len(message)<8 or len(message)>5000:
        flash("Please enter your name, a valid email, and a message of at least 8 characters.")
        return redirect("/#contact")
    db.table("contact_messages").insert({"name":name,"email":email,"message":message}).execute()
    flash("Thanks! Your message has been received.")
    return redirect("/#contact")

@app.route("/admin/login", methods=["GET","POST"])
def login():
    if session.get("admin"): return redirect("/admin")
    if request.method=="POST":
        user=request.form.get("username","")
        pw=request.form.get("password","")
        if hmac.compare_digest(user,os.environ.get("ADMIN_USERNAME","omer")) and os.environ.get("ADMIN_PASSWORD") and hmac.compare_digest(pw,os.environ["ADMIN_PASSWORD"]):
            session.clear(); session["admin"]=True
            return redirect(request.args.get("next") or "/admin")
        flash("Login details are incorrect.")
    body=r"""<main class="login"><a class="brand" href="/">MO &nbsp; {{site.brand}}</a><form class="panel" method="post"><input type="hidden" name="csrf_token" value="{{csrf_token()}}"><p class="eyebrow">PRIVATE ADMIN AREA</p><h1>Welcome back.</h1><p class="muted">Sign in to manage your portfolio.</p><label>Username<input name="username" required autocomplete="username"></label><label>Password<input type="password" name="password" required autocomplete="current-password"></label><button class="btn primary">Sign in →</button></form><a class="link" href="/">← Back to website</a></main>"""
    return render_template_string(BASE.replace("{% block body %}{% endblock %}",body),site=get_settings(),csrf_token=csrf._get_csrf_token)

@app.route("/admin/logout",methods=["POST"])
@admin_required
def logout():
    session.clear(); return redirect("/")

@app.route("/admin")
@admin_required
def dashboard():
    counts={k:len([i for i in get_items() if i["kind"]==k]) for k in KINDS}
    msgs=get_messages()
    body=ADMIN_BODY.replace("{% block admin %}{% endblock %}",r"""<p class="eyebrow">WORKSPACE OVERVIEW</p><h1>Your portfolio.</h1><p class="muted">Manage the information visitors see.</p><div class="cards">{% for k,v in counts.items() %}<a class="card" href="/admin/items/{{k}}"><p>{{kinds[k]}}</p><h2>{{v}}</h2><small class="link">Manage →</small></a>{% endfor %}</div><section class="panel"><h2>Recent messages ({{msgs|length}})</h2>{% for m in msgs[:8] %}<div class="row"><div><b>{{m.name}}</b> · {{m.email}}<p>{{m.message[:180]}}</p></div><small>{{m.created_at}}</small></div>{% else %}<p class="muted">No messages yet.</p>{% endfor %}<a class="link" href="/admin/messages">Open inbox →</a></section>""")
    return render_template_string(BASE.replace("{% block body %}{% endblock %}",body),counts=counts,msgs=msgs,kinds=KINDS,csrf_token=csrf._get_csrf_token)

@app.route("/admin/items/<kind>")
@admin_required
def items_page(kind):
    if kind not in KINDS: abort(404)
    rows=get_items(kind)
    inner=r"""<p class="eyebrow">CONTENT MANAGER</p><h1>{{heading}}</h1><p class="muted">Add, edit, or remove items. For images, paste a Cloudinary secure URL.</p><p><a class="btn primary" href="/admin/items/{{kind}}/new">+ Add new</a></p><section class="panel">{% for i in rows %}<div class="row"><div><b>{{i.title}}</b><p>{{i.subtitle}} · {{i.description[:130]}}</p></div><div><a class="link" href="/admin/items/{{kind}}/{{i.id}}/edit">Edit</a> <form style="display:inline" method="post" action="/admin/items/{{i.id}}/delete" onsubmit="return confirm('Delete this item?')"><input type="hidden" name="csrf_token" value="{{csrf_token()}}"><button class="smallbtn">Delete</button></form></div></div>{% else %}<p class="muted">No items yet.</p>{% endfor %}</section>"""
    body=ADMIN_BODY.replace("{% block admin %}{% endblock %}",inner)
    return render_template_string(BASE.replace("{% block body %}{% endblock %}",body),kind=kind,heading=KINDS[kind],rows=rows,kinds=KINDS,csrf_token=csrf._get_csrf_token)

@app.route("/admin/items/<kind>/new",methods=["GET","POST"])
@app.route("/admin/items/<kind>/<item_id>/edit",methods=["GET","POST"])
@admin_required
def item_edit(kind,item_id=None):
    if kind not in KINDS: abort(404)
    current=None
    if item_id:
        result=db.table("portfolio_items").select("*").eq("id",item_id).eq("kind",kind).single().execute()
        current=result.data
    if request.method=="POST":
        title=request.form.get("title","").strip()
        if not title:
            flash("Title is required."); return redirect(request.url)
        payload={"kind":kind,"title":title[:160],"subtitle":request.form.get("subtitle","").strip()[:200],
        "description":request.form.get("description","").strip(),"image_url":request.form.get("image_url","").strip()[:1000],
        "link":request.form.get("link","").strip()[:1000],"source_link":request.form.get("source_link","").strip()[:1000],
        "tags":request.form.get("tags","").strip()[:500],"date_label":request.form.get("date_label","").strip()[:80],
        "sort_order":int(request.form.get("sort_order") or 0)}
        if item_id: db.table("portfolio_items").update(payload).eq("id",item_id).execute()
        else: db.table("portfolio_items").insert(payload).execute()
        return redirect("/admin/items/"+kind)
    inner=r"""<p class="eyebrow">{{heading|upper}} / EDITOR</p><h1>{{'Edit item' if item else 'Add an item'}}</h1><p class="muted">Use a Cloudinary secure image URL for image fields.</p><form class="panel adminform" method="post"><input type="hidden" name="csrf_token" value="{{csrf_token()}}">{% for key,label in fields %}<label>{{label}}{% if key in ['description'] %}<textarea name="{{key}}" rows="4">{{item[key] if item else ''}}</textarea>{% else %}<input name="{{key}}" value="{{item[key] if item else ''}}" {% if key in ['link','source_link','image_url'] %}type="url"{% endif %} {% if key=='title' %}required{% endif %}></label>{% endif %}{% endfor %}<button class="btn primary">Save item</button> <a class="link" href="/admin/items/{{kind}}">Cancel</a></form>"""
    fields=[("title","Title *"),("subtitle","Subtitle / organization"),("description","Description"),("image_url","Cloudinary image URL"),("link","Live / verification URL"),("source_link","Source code URL"),("tags","Tags (comma-separated)"),("date_label","Date label"),("sort_order","Display order")]
    body=ADMIN_BODY.replace("{% block admin %}{% endblock %}",inner)
    return render_template_string(BASE.replace("{% block body %}{% endblock %}",body),heading=KINDS[kind],kind=kind,item=current,fields=fields,kinds=KINDS,csrf_token=csrf._get_csrf_token)

@app.route("/admin/items/<item_id>/delete",methods=["POST"])
@admin_required
def item_delete(item_id):
    result=db.table("portfolio_items").select("kind").eq("id",item_id).single().execute()
    kind=result.data["kind"]
    db.table("portfolio_items").delete().eq("id",item_id).execute()
    return redirect("/admin/items/"+kind)

@app.route("/admin/settings",methods=["GET","POST"])
@admin_required
def settings_page():
    data=get_settings()
    keys=[("name","Your name"),("brand","Personal brand"),("role","Role / tagline"),("headline","Hero headline"),("intro","Introduction"),("about","About me"),("ambition","Future ambition"),("location","Location"),("email","Public email"),("availability","Availability note"),("meta_description","SEO description"),("youtube","YouTube URL"),("instagram","Instagram URL"),("linkedin","LinkedIn URL"),("facebook","Facebook URL"),("github","GitHub URL")]
    if request.method=="POST":
        updated={k:request.form.get(k,"").strip() for k,_ in keys}
        db.table("site_settings").upsert({"id":1,"data":updated}).execute()
        flash("Website information updated.")
        return redirect("/admin/settings")
    inner=r"""<p class="eyebrow">SITE SETTINGS</p><h1>Personal information</h1><form class="panel adminform" method="post"><input type="hidden" name="csrf_token" value="{{csrf_token()}}">{% for k,label in keys %}<label>{{label}}{% if k in ['intro','about','ambition','meta_description'] %}<textarea name="{{k}}" rows="3">{{data[k]}}</textarea>{% else %}<input name="{{k}}" value="{{data[k]}}" {% if k in ['youtube','instagram','linkedin','facebook','github'] %}type="url"{% endif %}>{% endif %}</label>{% endfor %}<button class="btn primary">Save changes</button></form>"""
    body=ADMIN_BODY.replace("{% block admin %}{% endblock %}",inner)
    return render_template_string(BASE.replace("{% block body %}{% endblock %}",body),data=data,keys=keys,kinds=KINDS,csrf_token=csrf._get_csrf_token)

@app.route("/admin/messages")
@admin_required
def messages_page():
    msgs=get_messages()
    inner=r"""<p class="eyebrow">INBOX</p><h1>Contact messages</h1><section class="panel">{% for m in msgs %}<article class="row"><div><b>{{m.name}}</b> · {{m.email}}<p>{{m.message}}</p><small class="muted">{{m.created_at}}</small></div></article>{% else %}<p class="muted">Your inbox is empty.</p>{% endfor %}</section>"""
    body=ADMIN_BODY.replace("{% block admin %}{% endblock %}",inner)
    return render_template_string(BASE.replace("{% block body %}{% endblock %}",body),msgs=msgs,kinds=KINDS)

@app.errorhandler(500)
def error(_):
    return "Something went wrong. Check your Render logs and Supabase configuration.",500

if __name__=="__main__":
    app.run(debug=False)
