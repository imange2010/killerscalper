
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>KILLER SCALPER EA</title>
<style>
*{box-sizing:border-box;margin:0;padding:0}
body{background:#050505;color:white;font-family:Arial,sans-serif}
header{padding:20px 5%;background:#101010;border-bottom:2px solid red;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:15px}
.logo{font-size:25px;font-weight:bold}
.logo span,h1 span,.red{color:red}
nav a{color:white;text-decoration:none;margin:8px;font-size:14px}
.hero{padding:65px 7%;min-height:450px;display:flex;align-items:center;flex-wrap:wrap;gap:30px;background:radial-gradient(circle at 80%,#400000,#050505 60%)}
.hero-text{flex:1;min-width:260px}
.tag{background:#b00000;padding:12px 18px;border-radius:25px;display:inline-block;margin-bottom:25px}
h1{font-size:clamp(40px,7vw,75px);line-height:1.1}
.hero h2{margin:18px 0}
p{color:#bbb;line-height:1.8}
.robot{flex:1;min-width:230px;text-align:center}
.robot .symbol{font-size:150px;color:red;text-shadow:0 0 40px red}
.robot h2{font-size:35px}
.btn,button{display:inline-block;background:red;color:white;padding:15px 22px;border:0;border-radius:8px;text-decoration:none;font-weight:bold;cursor:pointer;margin-top:18px}
.outline{background:transparent;border:1px solid white;margin-left:8px}
section{padding:60px 7%;text-align:center}
.section-title{font-size:34px;margin-bottom:15px}
.sub{margin-bottom:30px}
.features{display:grid;grid-template-columns:repeat(auto-fit,minmax(190px,1fr));gap:18px}
.feature,.panel{background:#111;border:1px solid #333;border-radius:12px;padding:28px 18px}
.feature h3{color:red;margin:12px 0}
.icon{font-size:38px}
.panel{max-width:480px;margin:auto;border-color:red}
input{width:100%;padding:15px;margin:12px 0;background:#222;color:white;border:1px solid #555;border-radius:7px;font-size:16px}
.panel button{width:100%}
#status{margin-top:15px;color:#ff7777}
footer{padding:30px;text-align:center;background:#111;color:#aaa}
@media(max-width:600px){
header{justify-content:center}
nav{text-align:center;line-height:2.5}
.hero{padding:45px 6%}
.robot .symbol{font-size:100px}
}
</style>
</head>
<body>

<header>
<div class="logo">KS <span>KILLER SCALPER</span></div>
<nav>
<a href="#home">Home</a>
<a href="#about">About</a>
<a href="#features">Features</a>
<a href="#download">Download</a>
<a href="#license">License</a>
<a href="#dashboard">Dashboard</a>
</nav>
</header>

<div class="hero" id="home">
<div class="hero-text">
<div class="tag">⚡ TRADE SMARTER</div>
<h1>KILLER <span>SCALPER</span> EA</h1>
<h2>The Automated Forex Trading Robot</h2>
<p>Discover automated trading with KILLER SCALPER EA. Designed for traders using MetaTrader.</p>
<p>✓ Automated trading tools<br>
✓ License-controlled access<br>
✓ MetaTrader 5 project<br>
✓ Easy-to-use platform</p>
<a class="btn" href="#download">DOWNLOAD EA</a>
<a class="btn outline" href="#about">LEARN MORE</a>
</div>
<div class="robot">
<div class="symbol">⚙</div>
<h2>KILLER <span class="red">SCALPER</span></h2>
<p>FOREX TRADING ROBOT</p>
</div>
</div>

<section id="features">
<h2 class="section-title">OUR <span class="red">FEATURES</span></h2>
<p class="sub">Technology for automated trading.</p>
<div class="features">
<div class="feature"><div class="icon">📊</div><h3>Trading Tools</h3><p>Automated trading functionality.</p></div>
<div class="feature"><div class="icon">🔐</div><h3>License Protection</h3><p>Controlled access to the robot.</p></div>
<div class="feature"><div class="icon">⚡</div><h3>Automation</h3><p>Programmed trading rules.</p></div>
<div class="feature"><div class="icon">🖥️</div><h3>MetaTrader</h3><p>Designed for MetaTrader trading.</p></div>
</div>
</section>

<section id="about">
<h2 class="section-title">ABOUT <span class="red">US</span></h2>
<p>KILLER SCALPER EA is an automated trading robot project designed to give traders access to trading software and license management.</p>
<p>Trading involves risk. Profits are not guaranteed.</p>
</section>

<section id="download">
<h2 class="section-title">DOWNLOAD <span class="red">THE ROBOT</span></h2>
<p class="sub">Get the official KILLER SCALPER EA.</p>
<div class="panel">
<h3>EA DOWNLOAD</h3>
<p>The official robot file will be available here once uploaded.</p>
<button onclick="alert('The EA installation file has not been uploaded yet.')">DOWNLOAD EA</button>
</div>
</section>

<section id="license">
<h2 class="section-title">ACTIVATE YOUR <span class="red">LICENSE</span></h2>
<p class="sub">Enter your license key below.</p>
<div class="panel">
<h3>🔐 LICENSE ACTIVATION</h3>
<input id="licenseKey" type="text" placeholder="Enter your license key">
<button onclick="activateLicense()">ACTIVATE LICENSE</button>
<p id="status"></p>
</div>
</section>

<section id="dashboard">
<h2 class="section-title">CUSTOMER <span class="red">DASHBOARD</span></h2>
<div class="panel">
<h3>MY ACCOUNT</h3>
<p>Customer dashboard and license information will be connected here.</p>
<p>Account login system coming soon.</p>
</div>
</section>

<section id="admin">
<h2 class="section-title">MASTER <span class="red">ADMIN</span></h2>
<div class="panel">
<h3>ADMIN ACCESS</h3>
<p>Private license management system.</p>
<p>Master Admin authentication and key generation will be connected through Supabase.</p>
</div>
</section>

<footer>
<h3>KILLER <span class="red">SCALPER</span> EA</h3>
<p>Automated Forex Trading Robot</p>
<p>© 2026 KILLER SCALPER. All rights reserved.</p>
<p>Trading involves risk. No profits are guaranteed.</p>
</footer>

<script>
function activateLicense(){
const key=document.getElementById("licenseKey").value.trim();
const status=document.getElementById("status");
if(!key){
status.textContent="Please enter your license key.";
return;
}
status.textContent="License verification is not connected yet. Please try again later.";
}
</script>

</body>
</html>
