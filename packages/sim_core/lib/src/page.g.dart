// GENERATED from the simulation by tool/sim_port. Do not edit.
// dart format off

/// The simulation's style sheet.
const simCss = r'''

:root{color-scheme:dark;--bg:#0E1433;--deep:#0B0F26;--panel:#1B2457;--panel2:#24306B;--line:#2A3470;--ink:#F5F3FF;--dim:#C9CBEA;--gold:#FFC93C;--red:#FF5A6E;--cyan:#3DDCFF;--green:#39D98A;--orange:#FF8A3D;--purple:#B07CFF}
*{box-sizing:border-box;min-width:0}
html,body{height:100%;margin:0}
body{background:#070a1c;color:var(--ink);font:16px/1.4 Nunito,system-ui,sans-serif;overflow:hidden;display:flex;align-items:center;justify-content:center}
h1,h2,h3,p{margin:0}
button,input,select{font:inherit;color:inherit}
button{border:0;cursor:pointer;background:none;-webkit-tap-highlight-color:transparent}
button:focus-visible,select:focus-visible,input:focus-visible{outline:3px solid var(--gold);outline-offset:2px}
.disp{font-family:"Baloo 2",Nunito,sans-serif;font-weight:800;line-height:1.05}
#stage{position:relative;width:390px;height:844px;flex:none;transform-origin:center}
#phone{position:absolute;inset:0;border-radius:52px;background:var(--bg);overflow:hidden;box-shadow:0 0 0 10px #1a1f3a,0 0 0 12px #2c3466,0 30px 80px rgba(0,0,0,.6)}
body.bare #phone{border-radius:0;box-shadow:none}
#sky{position:absolute;inset:0;pointer-events:none}
#view{position:absolute;inset:0}
.scr{position:absolute;inset:0;display:flex;flex-direction:column;overflow:hidden}
.scroll{overflow-y:auto;overflow-x:hidden;flex:1;scrollbar-width:none}
.scroll::-webkit-scrollbar{display:none}
.hud{display:flex;align-items:center;gap:6px;padding:16px 16px 0}
.chip{display:flex;align-items:center;gap:5px;height:36px;padding:0 10px;border-radius:999px;background:var(--panel);font-weight:800;font-size:15px}
.chip svg{width:18px;height:18px}
.av{width:48px;height:48px;border-radius:50%;background:var(--gold);border:3px solid var(--ink);display:flex;align-items:center;justify-content:center;overflow:hidden;flex:none}
.grow{flex:1}
.card{background:var(--panel);border-radius:22px;padding:14px 16px}
.btn{display:flex;align-items:center;justify-content:center;gap:8px;min-height:56px;border-radius:999px;background:var(--gold);color:var(--deep);font-weight:800;font-size:18px;box-shadow:0 5px 0 #C9930E;padding:0 20px;width:100%}
.btn:active{transform:translateY(3px);box-shadow:0 2px 0 #C9930E}
.btn.dk{background:var(--panel2);color:var(--ink);box-shadow:0 5px 0 #121A45}
.btn.rd{background:var(--red);color:var(--deep);box-shadow:0 5px 0 #b83549}
.row{display:flex;gap:10px}
.dim{color:var(--dim)}
.small{font-size:13px}
.tag{display:inline-flex;align-items:center;gap:4px;font-size:12px;font-weight:800;padding:2px 8px;border-radius:999px}
nav.tabs{flex:none;height:76px;background:var(--deep);display:grid;grid-template-columns:repeat(4,minmax(0,1fr));font-size:12px;font-weight:800;padding-bottom:8px}
nav.tabs button{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px;color:var(--dim)}
nav.tabs button.on{color:var(--gold)}
nav.tabs svg{width:24px;height:24px}
#map{position:relative;flex:1;min-height:0}
.pl{position:absolute;display:flex;flex-direction:column;align-items:center;gap:3px;transform:translate(-50%,-50%)}
.pl .ball{border-radius:50%;border:5px solid var(--deep);box-shadow:inset -14px -10px 0 rgba(0,0,0,.2);display:flex;align-items:center;justify-content:center;color:var(--deep);font-family:"Baloo 2";font-weight:800}
.pl .nm{font-size:13px;font-weight:800;white-space:nowrap}
.pl>span{white-space:nowrap}
.pl.lock .ball{opacity:.5}
.pl.here .ball{outline:3px dashed var(--cyan);outline-offset:5px}
#shipOnMap{position:absolute;width:54px;height:54px;pointer-events:none}
.q{display:flex;align-items:center;gap:8px;font-size:14px;font-weight:700}
.q svg{width:20px;height:20px;flex:none}
.q.done span{color:var(--dim);text-decoration:line-through}
.bar{height:10px;border-radius:999px;background:var(--deep);overflow:hidden}
.bar i{display:block;height:100%;border-radius:999px;background:var(--gold)}
.phead{height:210px;position:relative;flex:none;overflow:hidden}
.back{position:absolute;top:16px;left:16px;width:48px;height:48px;border-radius:50%;background:var(--bg);display:flex;align-items:center;justify-content:center;z-index:2;flex:none}
.orbi{display:flex;gap:10px;align-items:flex-start;background:var(--panel);border-radius:18px;padding:12px 14px;font-size:15px;font-weight:700}
.orbi svg{flex:none}
.mis{display:flex;align-items:center;gap:12px;background:var(--panel);border-radius:16px;padding:8px 14px;width:100%;text-align:left;min-height:50px}
.mis .n{width:32px;height:32px;border-radius:50%;background:#2E3A7A;color:#fff;font-weight:800;display:flex;align-items:center;justify-content:center;flex:none}
.mis.done .n{background:var(--green);color:var(--deep)}
.mis.cur{background:var(--panel2);box-shadow:inset 0 0 0 3px var(--gold)}
.mis.cur .n{background:var(--gold)}
.mis.lock{background:#151C47;color:#9EA3D0;cursor:default}
.mis.lock .n{background:var(--line);color:#9EA3D0}
.mis .st{color:var(--gold);font-weight:800;letter-spacing:1px}
.ans{height:72px;border-radius:20px;border:3px solid var(--line);background:var(--panel);font-family:"Baloo 2";font-weight:800;font-size:32px;box-shadow:0 5px 0 var(--deep)}
.ans.ok{background:var(--green);border-color:var(--green);color:var(--deep)}
.ans.no{background:#4A2443;border-color:var(--red);color:#ffb3bd;animation:shake .35s}
@keyframes shake{25%{transform:translateX(-6px)}75%{transform:translateX(6px)}}
.eq{font-family:"Baloo 2";font-weight:800;font-size:56px;line-height:1;text-align:center;font-variant-numeric:tabular-nums}
.vis{display:flex;gap:14px;align-items:flex-end;justify-content:center;flex-wrap:wrap}
.vis:has(.blk){align-items:center}.blk{display:flex;gap:3px;align-items:center}
.ten{width:12px;height:max(54px,calc(var(--s,25px)*2 + 4px));border-radius:4px}
.ones{display:grid;grid-template-rows:repeat(var(--r,2),auto);grid-auto-flow:column;grid-auto-columns:var(--s,24px);gap:4px}
.ones .one{display:block;width:var(--s,24px);height:var(--s,24px)}
.arr{display:grid;gap:4px}
.arr i{width:12px;height:12px;border-radius:50%;background:var(--orange);display:block}
.fb{border-radius:20px;padding:12px 14px;display:flex;gap:12px;align-items:flex-start;min-height:88px}
.fly{position:absolute;width:26px;height:26px;pointer-events:none;animation:fly .9s ease-out forwards;z-index:30}
@keyframes fly{to{transform:translate(var(--dx),var(--dy)) scale(.4);opacity:0}}
.seg{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:6px;background:var(--deep);padding:5px;border-radius:999px}
.seg button{height:40px;border-radius:999px;font-weight:800;font-size:14px;color:var(--dim)}
.seg button.on{background:var(--gold);color:var(--deep)}
.grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:10px}
.it{background:var(--panel);border-radius:18px;padding:10px 6px 8px;display:flex;flex-direction:column;align-items:center;gap:4px;text-align:center;border:3px solid transparent;min-height:132px}
.it.eqd{border-color:var(--gold)}
.it .ico{width:64px;height:64px;display:flex;align-items:center;justify-content:center}
.it .ico svg,.it .ico img{width:64px;height:64px;object-fit:contain}
.it .ico .ship,.it .ico .pilot{width:64px;height:64px}
.it b{font-size:13px;line-height:1.15}
.it span{font-size:13px;font-weight:800}
.vault{background:#2A1A3A;border-radius:22px;padding:14px}
.vault .it{background:#4A2443}
#sheet{position:absolute;inset:0;background:rgba(5,8,25,.72);display:none;align-items:flex-end;z-index:40}
#sheet.on{display:flex}
#sheet .in{width:100%;background:var(--panel);border-radius:28px 28px 0 0;padding:22px 18px 26px;max-height:calc(100% - 138px);overflow:auto;display:flex;flex-direction:column;gap:12px}
#sheet h2{font-family:"Baloo 2";font-size:28px;line-height:1.05}
.inp{width:100%;font-size:22px;padding:12px 14px;border-radius:16px;border:3px solid var(--line);background:var(--deep);font-weight:800}
#travel{position:absolute;inset:0;z-index:50;display:none;flex-direction:column;align-items:center;justify-content:center;gap:16px;background:radial-gradient(circle,#24306B,#0E1433 70%);overflow:hidden}
#travel.on{display:flex}
#travel .shp{width:140px;height:140px;animation:zoom 1.4s ease-in forwards}
@keyframes zoom{from{transform:translateY(90px) scale(.7)}to{transform:translateY(-160px) scale(1.1)}}
.streak{position:absolute;width:2px;background:linear-gradient(transparent,#cfe0ff);animation:warp .5s linear infinite;top:0}
@keyframes warp{from{transform:translateY(-140px)}to{transform:translateY(900px)}}
.stat3{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:8px;text-align:center}
.stat3 div{background:var(--panel);border-radius:18px;padding:12px 4px}
.stat3 b{display:block;font-family:"Baloo 2";font-size:26px;line-height:1.1}
.set{display:flex;justify-content:space-between;align-items:center;gap:10px;padding:10px 0;border-top:1px solid var(--line)}
.sel{background:var(--deep);border:2px solid var(--line);border-radius:12px;padding:8px 10px;font-weight:800;min-height:44px;font-size:16px}
.chest{display:inline-block;animation:wob 1s ease-in-out infinite}
@keyframes wob{50%{transform:rotate(-6deg) scale(1.06)}}
@keyframes spin{to{transform:rotate(360deg)}}
#vp{position:relative;flex:1;min-height:0;overflow:hidden;touch-action:none;cursor:crosshair;outline:none}
#world{position:absolute;left:0;top:0;will-change:transform}
#shipW{position:absolute;left:0;top:0;width:84px;height:84px;z-index:3;pointer-events:none}
#ride{position:absolute;left:0;top:0;z-index:2;pointer-events:none}
.pl2{position:absolute;display:flex;flex-direction:column;align-items:center;gap:3px;transform:translateX(-50%);transition:opacity .8s}
.pl2 .ball{border-radius:50%;border:5px solid var(--deep);box-shadow:inset -14px -10px 0 rgba(0,0,0,.2);display:flex;align-items:center;justify-content:center;color:var(--deep);font-family:"Baloo 2";font-weight:800}
.pl2 .nm{font-size:13px;font-weight:800;white-space:nowrap}
.pl2>span{white-space:nowrap}
.pl2.lock .ball{opacity:.55}
.pl2.hid{opacity:0;pointer-events:none}
.blip{position:absolute;width:18px;height:18px;margin:-9px 0 0 -9px;border-radius:50%;background:#3DDCFF;opacity:0;box-shadow:0 0 0 6px rgba(61,220,255,.25),0 0 0 16px rgba(61,220,255,.1);animation:blink 1.4s ease-in-out infinite;transition:opacity .4s}
@keyframes blink{50%{transform:scale(.6)}}
.pod{position:absolute;margin:-28px 0 0 -28px;animation:drift 3s ease-in-out infinite}
@keyframes drift{50%{transform:translateY(-8px) rotate(8deg)}}
.wl{position:absolute;transform:translateX(-50%);font-size:12px;font-weight:800;color:#C9CBEA;white-space:nowrap}
#mini{position:absolute;right:10px;top:8px;background:rgba(11,15,38,.82);border:2px solid #2A3470;border-radius:12px}
#toast{position:absolute;left:calc(50% - 50px);top:14px;transform:translate(-50%,-120px);background:#24306B;color:#F5F3FF;font-weight:800;padding:8px 16px;border-radius:18px;text-align:center;z-index:5;pointer-events:none;width:max-content;max-width:min(240px,calc(100% - 120px));font-size:14px}
#toast.show{animation:toast 3s ease forwards}
@keyframes toast{10%,80%{transform:translate(-50%,0)}100%{transform:translate(-50%,-80px)}}
#hintTxt{position:absolute;left:16px;right:110px;top:14px;color:#C9CBEA;font-weight:700;transition:opacity .6s;pointer-events:none}
.vbtns{position:absolute;left:12px;right:12px;bottom:10px;display:flex;flex-wrap:wrap-reverse;gap:8px;justify-content:flex-end;z-index:4}
.vbtns .btn{font-size:16px;padding:0 16px}
img{max-width:100%}
.ship{position:relative;width:100%;height:100%}
.ship img,.ship>svg{position:absolute;inset:0;width:100%;height:100%;object-fit:contain;transform:scale(1.15);max-width:none}
.ship img.flame{animation:flick .18s steps(2) infinite}
@keyframes flick{50%{opacity:.7}}
.pilot{position:relative;width:100%;height:100%}
#wv{position:relative;flex:1;min-height:0;overflow:hidden;touch-action:none;cursor:pointer;outline:none}
#ww{position:absolute;left:0;top:0;will-change:transform}
.wprop{position:absolute;transform:translate(-50%,-100%);pointer-events:none}.wprop img{display:block;filter:drop-shadow(0 8px 6px rgba(0,0,0,.45))}
.wprop.seen img{filter:grayscale(.6) brightness(.8) drop-shadow(0 8px 6px rgba(0,0,0,.45))}.wprop .pimg{filter:drop-shadow(0 8px 6px rgba(0,0,0,.45))}.wprop.seen .pimg{filter:grayscale(.6) brightness(.8) drop-shadow(0 8px 6px rgba(0,0,0,.45))}
.wprop .spark{position:absolute;left:50%;top:-6px;width:14px;height:14px;margin-left:-7px;border-radius:50%;background:#FFE58A;box-shadow:0 0 12px #FFE58A;animation:blink 1.4s ease-in-out infinite}
.wme{position:absolute;width:84px;height:105px;margin:-98px 0 0 -42px;pointer-events:none}.wme>*{position:absolute;inset:0;width:100%;height:100%}.wme .pilot{transition:transform .15s}.wme.l .pilot{transform:scaleX(-1)}.wme.mv .pilot{animation:wbob .32s ease-in-out infinite}
@keyframes wbob{50%{translate:0 -4px}}
.wsh{position:absolute;width:46px;height:14px;margin:-7px 0 0 -23px;border-radius:50%;background:rgba(0,0,0,.35);pointer-events:none}
.wbot{position:absolute;width:64px;height:64px;margin:-60px 0 0 -32px;pointer-events:none}
.wpad{position:absolute;transform:translate(-50%,-50%);pointer-events:none}
.wst{position:absolute;transform:translate(-50%,-100%);display:flex;flex-direction:column;align-items:center;pointer-events:none}
.wst .ic{position:relative;filter:drop-shadow(0 6px 4px rgba(0,0,0,.4))}
.spr{background-repeat:no-repeat;background-position:0 0;animation-name:sprx;animation-iteration-count:infinite}.spr.stop{animation:none}.spr.once{animation-iteration-count:1;animation-fill-mode:forwards}
@keyframes sprx{to{background-position:100% 0}}
@keyframes ax{from{background-position-x:var(--a0,0%)}to{background-position-x:var(--ax)}}
.ricon{width:28px;height:28px;flex:none}
.wfx{position:absolute;pointer-events:none;transform:translate(-50%,-50%)}
.wst .nm{margin-top:4px;padding:2px 10px;border-radius:999px;background:#0B0F26d9;font-weight:800;font-size:15px;white-space:nowrap}
.wsym{position:absolute;font-family:'Baloo 2',sans-serif;font-weight:800;color:#fff;pointer-events:none;line-height:1}
.mrock{position:absolute;width:92px;height:92px;margin-left:-46px;background:center/contain no-repeat;display:flex;align-items:center;justify-content:center;padding-top:16px;font-weight:800;font-size:24px;color:#14182f;text-shadow:0 0 6px #fff,0 0 2px #fff}
.mrock.no{opacity:0;transform:scale(1.4);transition:opacity .3s,transform .3s}.mrock.ok{opacity:0}
.qvis{max-height:120px;overflow:hidden;display:flex;justify-content:center;transform-origin:top center}.qvis .vis{transform:scale(.85)}
.mground{position:absolute;left:0;right:0;bottom:0;height:16px;opacity:.6;border-radius:12px 12px 0 0}
.mcard{aspect-ratio:80/104;position:relative;background:url(art/mg_card_back.webp) center/100% 100% no-repeat;display:flex;align-items:center;justify-content:center;font-weight:800;font-size:22px;color:#C9CBEA;padding:4px;text-align:center;line-height:1.1;transition:transform .2s}
.mcard.up{background-image:url(art/mg_card_front.webp)}.mcard span{position:relative;z-index:1}.mcard.up span{padding:4px 6px;border-radius:10px;font-size:17px}.mcard.up.q span{background:#7A45D6;color:#fff;font-size:15px}.mcard.up.a span{background:#FFC93C;color:#14182f}
.mcard.ok::before{content:'';position:absolute;inset:-9%;background:url(art/mg_card_match.webp) center/100% 100% no-repeat}
.radar{display:flex;align-items:center;gap:8px;padding:6px 12px;border-radius:999px;background:rgba(11,15,38,.82);font-weight:800;font-size:14px}
.radar i{display:block;width:70px;height:10px;border-radius:6px;background:#24306B;overflow:hidden}.radar i b{display:block;height:100%;border-radius:6px;transition:width .4s,background .4s}
.pilot-pet{position:absolute;right:-14%;bottom:-2%;width:40%;height:40%}
.luma{position:relative;width:100%}
.av{position:relative}
.rkw{position:relative;flex:none}
.ob{gap:14px;padding-top:26px}.obtop{min-height:118px}.obtop{display:flex;gap:16px;align-items:center;padding:0 16px}
.obgrid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:10px;padding:0 16px}
.obc{display:flex;flex-direction:column;align-items:center;gap:2px;padding:8px 4px;border-radius:22px;background:#1B2457;border:4px solid #2E3A7A;color:#F5F3FF;font:800 18px 'Baloo 2',sans-serif;cursor:pointer}.obc.on{border-color:#FFC93C;background:#24306B}.obc .ship{width:104px;height:104px}.obgrid.three{grid-template-columns:repeat(3,minmax(0,1fr))}
.obtop>img:first-child,.fsay>img:first-child{transform-origin:50% 100%}#phone:has(.sayBtn.on) .obtop>img:first-child,#phone:has(.sayBtn.on) .fsay>img:first-child{animation:sgtalk .34s ease-in-out infinite alternate;filter:drop-shadow(0 0 10px #3DDCFF)}
.ob>.obdots{padding:0 20px;height:44px;align-items:center;margin-top:-18px}.obsay{position:relative;flex:1;background:#F5F3FF;color:#0B0F26;border-radius:22px;padding:10px 14px 12px}.obsay::before{content:"";position:absolute;left:-15px;top:50%;margin-top:-11px;border:11px solid transparent;border-right:17px solid #F5F3FF;border-left:0}.obsay b{display:block;font:800 15px/1 'Baloo 2';color:#5B3FC4}.obsay h1{font-size:25px;line-height:1.08;margin:3px 0 0}
.obtop>img:first-child{margin:0 2px 0 -8px;animation:obin .7s cubic-bezier(.3,1.4,.6,1),sgidle 2.8s .7s ease-in-out infinite}@keyframes obin{from{opacity:0;transform:translate(-90px,60px) scale(.3) rotate(-25deg)}}#phone:has(.sayBtn.on) .obsay{box-shadow:0 0 0 4px #3DDCFF}
.obpil{display:grid;grid-template-columns:1fr 1fr;gap:12px;width:100%}.obpil .obc{padding:8px;position:relative}.obpil span{display:block;width:100%;max-width:176px;aspect-ratio:12/13;margin:auto}#phone:has(.ob) .sayBtn{top:14px!important;right:72px!important}#sheet .obpil span{width:84px;height:92px}.obpil .on::after{content:"";position:absolute;right:8px;top:8px;width:34px;height:34px;border-radius:50%;background:#39D98A url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%230B0F26' stroke-width='4' stroke-linecap='round'%3E%3Cpath d='M5 12.500l4.500 4.500L19 7'/%3E%3C/svg%3E") center/24px no-repeat}
.obdots{display:flex;gap:6px}.obdots i{width:22px;height:8px;border-radius:4px;background:#2E3A7A}.obdots i.on{background:#3DDCFF}
.obfoot{margin-top:auto;display:flex;flex-direction:column;gap:10px;padding:0 18px 22px}.obmid{display:flex;flex-direction:column;align-items:center;gap:10px;padding:0 18px}
#obN{width:100%;height:68px;border-radius:22px;border:4px solid #3DDCFF;background:#F5F3FF;color:#0B0F26;font:800 30px 'Baloo 2',sans-serif;text-align:center;padding:0 12px}#obN::placeholder{color:#5b628f}
.swt{display:grid;grid-template-columns:repeat(4,64px);justify-content:center;gap:12px}.swt button{width:64px;height:64px;border-radius:50%;border:4px solid #2E3A7A;cursor:pointer;padding:0;display:flex;align-items:center;justify-content:center}.swt button.on{border-color:#fff;box-shadow:0 0 0 4px #FFC93C}
.obnm{display:grid;grid-template-columns:1fr 1fr;gap:10px;width:100%}
.pnm{color:#0B0F26!important;box-shadow:0 4px 0 #8a93c4!important}.pnm[aria-pressed="true"]{outline:5px solid #FFC93C;outline-offset:2px}.pnm:nth-child(4n+1){background:#CFE8FF!important}.pnm:nth-child(4n+2){background:#FFEBA8!important}.pnm:nth-child(4n+3){background:#E3D4FF!important}.pnm:nth-child(4n){background:#FFD7BD!important}
#fdrag{position:absolute;inset:0;touch-action:none;cursor:pointer}#fbt{position:absolute;left:24px;width:calc(100% - 48px);bottom:28px;z-index:4}
.agegrid{display:grid;grid-template-columns:repeat(4,1fr);gap:10px;padding:0 18px}
.obage{height:64px;border-radius:18px;background:#1A2150;color:#F5F3FF;font:800 26px 'Baloo 2',sans-serif;border:3px solid transparent}.obage.on{background:#FFC93C;color:#0B0F26;border-color:#fff}
.rk{position:absolute;right:-7px;top:-5px;min-width:22px;height:22px;padding:0 4px;border-radius:11px;background:#3DDCFF;color:#0B0F26;font:800 12px/18px Nunito,sans-serif;text-align:center;border:2px solid #0B0F26;pointer-events:none}
.xpb{position:absolute;left:3px;right:3px;bottom:-8px;height:5px;border-radius:3px;background:#24306B;overflow:hidden;pointer-events:none}.xpb i{display:block;height:100%;background:#3DDCFF;transition:width .5s}
.xpf{position:absolute;right:24px;top:64px;z-index:33;color:#3DDCFF;font:800 18px Nunito,sans-serif;text-shadow:0 2px 6px #000;pointer-events:none;animation:xpf 1.6s ease-out forwards}
@keyframes xpf{0%{opacity:0;transform:translateY(14px)}20%{opacity:1;transform:translateY(0)}100%{opacity:0;transform:translateY(-26px)}}
.pl2.mglow .globe{filter:drop-shadow(0 0 12px var(--pc)) drop-shadow(0 0 4px var(--pc))}
.pl2.mgold .globe{filter:drop-shadow(0 0 8px #FFE08A) drop-shadow(0 0 22px #FFC93C)}
.chn{flex:none;width:26px;height:26px;border-radius:50%;background:#24306B;color:#C9CBEA;font-weight:800;font-size:13px;display:flex;align-items:center;justify-content:center}.chn.ok{background:#39D98A;color:#0B0F26}.chn.cur{background:#FFC93C;color:#0B0F26}
.twk{animation:twk 2.6s ease-in-out infinite alternate}@keyframes twk{from{opacity:.35}to{opacity:1}}
.wobj{position:absolute;transform:translate(-50%,-50%);pointer-events:none}
.spin30{animation:spin 40s linear infinite}
.wallspin{animation:spin 90s linear infinite;opacity:.95}
.bob{animation:drift 4s ease-in-out infinite}
.reglock{filter:brightness(.45) saturate(.6)}
.metzone{position:absolute;width:220px;height:220px;border-radius:50%;border:2px dashed rgba(255,138,61,.6);background:radial-gradient(rgba(255,138,61,.14),transparent 70%)}
.pl2 .globe{filter:drop-shadow(0 0 14px rgba(120,200,255,.35));max-width:none}
.pl2.lock .globe{filter:grayscale(.6) brightness(.65)}
.evtimg{width:100%;aspect-ratio:15/8;object-fit:cover;border-radius:16px;display:block;flex:none}
.fxs{position:absolute;pointer-events:none;z-index:60}
.room{display:flex;gap:6px;flex-wrap:wrap;align-items:flex-end;min-height:120px;border-radius:16px;padding:10px;background:#0B0F26 url(art/base_interior.webp) center/cover}
.wride{position:absolute;left:2%;right:2%;top:37.7%;animation:wride 1.8s ease-in-out forwards}
@keyframes wride{from{transform:translateX(-30%) translateY(6%)}to{transform:translateX(30%) translateY(-6%)}}
.tbg{position:absolute;inset:0;background-size:cover;background-position:center;animation:tbgz 1.9s ease-out forwards}
@keyframes tbgz{from{transform:scale(1.18)}to{transform:scale(1)}}
#world{background:#0B0F26 url(art/env_space_tile.webp) repeat;background-size:512px}
.shake{animation:shake .4s 2}
#fog{position:absolute;left:0;top:0;width:5000px;height:4500px;pointer-events:none}
.cache{position:absolute;margin:-20px 0 0 -20px;opacity:0;filter:drop-shadow(0 0 8px #FFC93C);animation:drift 2.4s ease-in-out infinite}
.npc{position:absolute;margin:-32px 0 0 -32px;animation:drift 3.4s ease-in-out infinite}
.npc .wl{transform:translateX(-50%)}
.bub{position:absolute;right:-12px;top:-14px;background:#FFC93C;color:#0B0F26;border:2px solid #0B0F26;border-radius:10px;padding:0 6px;font-weight:900;font-size:12px;white-space:nowrap}
.mud{position:absolute;margin:-44px 0 0 -55px;animation:wob 1.6s ease-in-out infinite}
.mud .wl{transform:translateX(-50%)}
#whaleW{position:absolute;left:0;top:0;width:180px;pointer-events:none;z-index:2}
.moon{position:absolute;display:flex;flex-direction:column;align-items:center;gap:2px;transform:translateX(-50%);pointer-events:none}
.moon img{animation:spin60 60s linear infinite}.moon.done{opacity:.55}
@keyframes spin60{to{transform:rotate(360deg)}}
.trafW{position:absolute;left:0;top:0;width:54px;height:54px;pointer-events:none;z-index:1;opacity:.92}
.shoot{position:absolute;width:150px;height:3px;border-radius:3px;background:linear-gradient(90deg,rgba(255,255,255,0),#fff 70%,#FFE58A);pointer-events:none;z-index:1;animation:shoot 1.1s ease-out forwards;filter:drop-shadow(0 0 6px #fff)}
@keyframes shoot{0%{opacity:0;transform:var(--r) translateX(0)}15%{opacity:1}100%{opacity:0;transform:var(--r) translateX(420px)}}
#cometW{position:absolute;left:0;top:0;pointer-events:none;z-index:2;filter:drop-shadow(0 0 10px #FFE08A)}
.wl.gate{font-size:14px;background:rgba(11,15,38,.75);padding:2px 10px;border-radius:999px}
.wallp{animation:wallp 6s linear infinite}
@keyframes wallp{to{stroke-dashoffset:-380}}
.metl{animation:metf 1.8s linear infinite;opacity:0}
@keyframes metf{0%{opacity:0;transform:translate(30px,-30px)}25%{opacity:1}100%{opacity:0;transform:translate(-50px,50px)}}
button.chip{border:0;color:inherit;font:inherit;font-weight:800;cursor:pointer}
#landBtn{animation:wob 1s ease-in-out infinite}
.qbar{display:flex;align-items:center;gap:10px;margin:8px 16px 8px;padding:10px 14px;text-align:left;width:auto}
.route{background:#0B0F26;border-radius:16px;padding:10px 14px;text-align:left;border:3px solid transparent;width:100%}
.spinslow{animation:spin 6s linear infinite;transform-origin:center;transform-box:fill-box}
.pulse{animation:pls 1.6s ease-in-out infinite}
@keyframes pls{50%{opacity:.2}}
.fxfade{animation:fxf .9s ease-out forwards}
@keyframes fxf{to{opacity:0}}
.fxpuff{animation:fxp .9s ease-out forwards;transform-box:fill-box;transform-origin:center}
@keyframes fxp{to{opacity:0;transform:scale(2.6)}}
.bigstar{position:absolute;left:50%;top:40%;width:160px;height:160px;margin:-80px 0 0 -80px;z-index:31;pointer-events:none;animation:jump 1.6s ease-out forwards;filter:drop-shadow(0 0 18px rgba(255,201,60,.7))}
@keyframes jump{0%{transform:translateY(160px) scale(.3) rotate(-40deg);opacity:0}22%{transform:translateY(-50px) scale(1.15) rotate(10deg);opacity:1}38%{transform:translateY(-20px) scale(1) rotate(0)}58%{transform:translateY(-30px) scale(1.06) rotate(-4deg)}78%{transform:translateY(-18px) scale(1) rotate(3deg)}100%{transform:translateY(-20px) scale(1) rotate(0)}}
.glim{animation:glim .7s ease-out}
@keyframes glim{0%{transform:scale(1);box-shadow:0 0 0 0 rgba(255,224,138,0)}30%{transform:scale(1.25);box-shadow:0 0 18px 6px rgba(255,224,138,.9)}100%{transform:scale(1);box-shadow:0 0 0 0 rgba(255,224,138,0)}}
.tship{position:absolute;left:50%;top:50%;width:120px;height:120px;margin:-60px 0 0 -60px}
.m-warp .tship{animation:zoom 1.8s ease-in forwards}
.m-boost .tship{animation:boost 1.8s ease-in forwards}
@keyframes boost{0%,40%{transform:translate(0,40px)}10%,30%{transform:translate(-4px,40px)}20%{transform:translate(4px,40px)}100%{transform:translate(0,-720px) scale(1.1)}}
.puff{position:absolute;border-radius:50%;background:#C9CBEA;opacity:0;animation:puff 1.4s ease-out forwards}
@keyframes puff{0%{opacity:.9;transform:scale(.3)}100%{opacity:0;transform:scale(2.4) translateY(30px)}}
.m-hyper .tship{animation:hyper 1.8s ease-in forwards}
@keyframes hyper{0%{transform:scale(1)}55%{transform:scale(1.25)}70%{transform:scale(.02);opacity:1}71%,100%{opacity:0}}
.flash{position:absolute;inset:0;background:#fff;opacity:0;animation:flash 1.8s linear forwards}
@keyframes flash{0%,66%{opacity:0}72%{opacity:1}100%{opacity:0}}
.hline{position:absolute;left:50%;top:50%;height:2px;width:260px;transform-origin:0 50%;background:linear-gradient(90deg,transparent,#fff);opacity:0;animation:hl 1.8s ease-in forwards}
@keyframes hl{0%,55%{opacity:0;width:0}75%{opacity:1;width:300px}100%{opacity:0;width:420px}}
.m-worm .tship{animation:spiral 1.8s ease-in forwards}
@keyframes spiral{0%{transform:translateY(260px) rotate(0) scale(1)}100%{transform:translateY(0) rotate(900deg) scale(0);opacity:.2}}
.ring{position:absolute;left:50%;top:50%;border-radius:50%;border:6px solid;animation:ring 1.6s linear infinite}
@keyframes ring{from{transform:translate(-50%,-50%) rotate(0) scale(1.2);opacity:.2}50%{opacity:1}to{transform:translate(-50%,-50%) rotate(360deg) scale(.2);opacity:0}}
.m-comet .ride{position:absolute;left:50%;top:50%;width:220px;height:220px;margin:-110px 0 0 -110px;animation:cometgo 1.8s ease-in-out forwards}
@keyframes cometgo{from{transform:translate(-280px,360px) rotate(-12deg)}to{transform:translate(300px,-420px) rotate(-12deg)}}
.m-rainbow .tship{left:0;top:0;margin:0;width:90px;height:90px;offset-path:path('M-40 700 Q195 80 430 700');offset-rotate:auto 90deg;animation:along 1.8s ease-in-out forwards}
@keyframes along{from{offset-distance:0%}to{offset-distance:100%}}
.arc{stroke-dasharray:1200;stroke-dashoffset:1200;animation:draw 1.1s ease-out forwards}
@keyframes draw{to{stroke-dashoffset:0}}
.m-beam .tship{animation:beamup 1.8s steps(1) forwards}
@keyframes beamup{0%,20%,40%{opacity:1}10%,30%,50%{opacity:.25}60%,100%{opacity:0}}
.beam{position:absolute;left:50%;top:0;bottom:0;width:150px;margin-left:-75px;background:linear-gradient(90deg,transparent,rgba(61,220,255,.55),transparent);animation:beam 1.8s ease-in-out forwards;transform-origin:top}
@keyframes beam{0%{transform:scaleY(0)}25%,75%{transform:scaleY(1);opacity:1}100%{opacity:0}}
.spark{position:absolute;width:8px;height:8px;border-radius:50%;background:#fff;animation:spk 1.8s ease-out forwards}
@keyframes spk{0%,40%{opacity:0}60%{opacity:1}100%{opacity:0;transform:translateY(-200px)}}
.m-whale .ride{position:absolute;left:50%;top:50%;width:300px;height:200px;margin:-100px 0 0 -150px;animation:swim 1.8s ease-in-out forwards}
@keyframes swim{0%{transform:translate(-460px,30px)}50%{transform:translate(0,-10px)}100%{transform:translate(460px,30px)}}
.lite{background:#F5F3FF;color:#14182f}
.lite .box{background:#fff;border-radius:20px;padding:16px;display:flex;flex-direction:column;gap:12px}
.lite .mut{color:#4a5080}
.lite .bar{background:#E3E4F7}
.lite .set{border-color:#E3E4F7}
.lite .sel{background:#F5F3FF;border-color:#d6d8ef;color:#14182f}
#note{position:fixed;left:16px;bottom:12px;font-size:13px;color:#8d93c4;max-width:260px}
#arena{position:relative;flex:1;min-height:200px}
#bossI{position:absolute;left:50%;top:28px;transform:translateX(-50%);filter:drop-shadow(0 10px 10px rgba(0,0,0,.5))}.bobb{animation:drift 2.6s ease-in-out infinite}
#bossI.angry{filter:drop-shadow(0 0 16px #FF5A6E)}#bossI.angry .bobb{animation:shake .4s linear infinite}
#bship{position:absolute;left:50%;bottom:0;width:84px;height:84px;margin-left:-42px}
#bshield{position:absolute;inset:-12px;border-radius:50%;border:3px solid #3DDCFF;opacity:0;background:radial-gradient(transparent 55%,rgba(61,220,255,.35))}#bshield.on{opacity:.9}#bshield.hit{animation:shhit .6s ease-out}
@keyframes shhit{0%{opacity:1;transform:scale(1.15)}100%{opacity:0;transform:scale(1)}}
.shd{display:inline-block;width:14px;height:14px;border-radius:50%;background:#24306B;border:2px solid #6C76B8}.shd.on{background:#3DDCFF;border-color:#fff}.shd.g.on{background:#FFC93C}
.laser{width:8px;height:44px;margin:-22px 0 0 -4px;border-radius:6px;background:#fff;box-shadow:0 0 14px 5px #3DDCFF}.laser.big{width:26px;height:80px;margin:-40px 0 0 -13px;box-shadow:0 0 30px 14px #FFC93C}
.bdmg{position:absolute;z-index:5;font:800 26px 'Baloo 2',sans-serif;text-shadow:0 2px 6px #000;white-space:nowrap;pointer-events:none;animation:xpf .9s ease-out forwards}
.bfig{height:96px;overflow:hidden;display:flex;justify-content:center}.bfig svg{height:96px;width:auto}
#bbtn .btn,.trow .btn{min-height:48px;font-size:16px;padding:0 12px}.btn:disabled{opacity:.5;cursor:default}
.superb{animation:wob .6s ease-in-out infinite;box-shadow:0 5px 0 #C9930E,0 0 22px #FFC93C}
.pwb span{white-space:nowrap}
#sheet .in:has(#saga){height:100%;max-height:100%;border-radius:0;padding:0!important;background:#0B0F26 url(art/env_space_tile.webp) 0 0/512px;overflow:hidden}
#phone:has(#sheet.on #saga.film)>.sayBtn{display:none}#saga.film .sgdots{gap:6px;top:30px;right:52px}#saga.film .sgdots i{width:8px;height:8px}
.sgmem{position:absolute;inset:0;background:radial-gradient(circle at 50% 45%,#5a4a9c,#2b2a6b 55%,#141a45)}.sgtiny{position:absolute}.sgnum b{position:absolute;width:46px;text-align:center;font:800 46px 'Baloo 2';color:#FFC93C}.sgnum .n2{color:#3DDCFF}.sgnum .n3{color:#FF9EC4}.sgbub{position:absolute;border-radius:50%;border:2px solid #ffffffb0;background:radial-gradient(circle at 32% 28%,#fff9,#8fe3ff33 45%,#c9a6ff44)}
.sgfact{display:flex;align-items:center;gap:10px;font-weight:700;font-size:16px;padding:6px 0;margin:0}.sgfact svg{flex:none}
#sheet .in>#saga{position:absolute;inset:0;overflow:hidden;padding:0!important}#sgst{position:absolute;inset:0;pointer-events:none}.sgbg{position:absolute;inset:0;background:center/cover no-repeat}
.sga{position:absolute;transition:filter .3s,scale .3s,opacity .3s}.sgl{left:14px;bottom:290px;transform-origin:50% 100%}.sgr{right:8px;bottom:300px;transform-origin:50% 100%}.sgt{left:25px;top:120px}.sga.dim{filter:brightness(.62);scale:.92}
.sgb{position:relative;transform-origin:50% 100%;animation:sgidle 2.8s ease-in-out infinite}.sgt .sgb{transform-origin:50% 50%}.talk .sgb{animation:sgtalk .34s ease-in-out infinite alternate}.sgr.talk .sgb{animation-name:sgtalkr}.sgt.talk .sgb{animation:sgwhale .9s ease-in-out infinite alternate}
@keyframes sgidle{50%{transform:translateY(-7px)}}@keyframes sgtalk{from{transform:scale(1.04,.95) rotate(-2deg)}to{transform:scale(.97,1.06) rotate(2.5deg) translateY(-5px)}}@keyframes sgtalkr{from{transform:scale(1.05,.94) rotate(2deg)}to{transform:scale(.97,1.07) rotate(-3deg) translateY(-6px)}}@keyframes sgwhale{from{transform:rotate(-3deg) translateY(4px)}to{transform:rotate(3deg) translateY(-9px) scale(1.03)}}
.sgc{opacity:0}.talk .sgo{animation:sgflap .34s steps(1) infinite}.talk .sgc{animation:sgflap .34s steps(1) -.17s infinite}@keyframes sgflap{0%{opacity:1}50%{opacity:0}}.talk .sgp{animation:sghop .36s ease-out infinite alternate}@keyframes sghop{to{transform:translateY(-16px)}}
.inl{animation:sginl .45s ease-out}.inr{animation:sginr .45s ease-out}.int{animation:sgint .7s ease-out}@keyframes sginl{from{transform:translateX(-260px)}}@keyframes sginr{from{transform:translateX(260px)}}@keyframes sgint{from{transform:translateX(-380px)}}
.sga.outl{transform:translateX(-300px);transition:transform .4s ease-in}.sga.outr{transform:translate(320px,-120px) rotate(14deg);transition:transform .6s ease-in}.sga.outt{opacity:0}
:is(.sga,.sgmud).sad .sgb{animation-duration:1.1s}:is(.sga,.sgmud).sad .sgb::before,:is(.sga,.sgmud).sad .sgb::after{content:"";position:absolute;left:37%;top:52%;width:11px;height:15px;border-radius:50% 50% 50% 50%/65% 65% 35% 35%;background:#7FE3FF;animation:sgtear 1.7s ease-in infinite}:is(.sga,.sgmud).sad .sgb::after{left:58%;animation-delay:.8s}@keyframes sgtear{from{transform:none;opacity:0}15%{opacity:1}to{transform:translateY(80px);opacity:0}}.sga.joy .sgb{filter:brightness(1.12) saturate(1.1)}
#sgtx{position:absolute;left:14px;right:14px;bottom:104px}.sgsay{position:relative;background:#F5F3FF;color:#0B0F26;border-radius:24px;padding:12px 18px 16px;min-height:112px;animation:sgpop .25s ease-out}.sgsay b{font:800 16px 'Baloo 2';color:#7A45D6}.sgsay p{margin:0;font:800 23px/1.2 'Baloo 2'}.sgsay::before{content:"";position:absolute;top:-17px;left:70px;border:10px solid transparent;border-bottom:18px solid #F5F3FF;border-top:0}.sgsay.sr::before{left:auto;right:80px}.sgsay.st::before{left:50%;margin-left:-10px}@keyframes sgpop{from{transform:scale(.92);opacity:0}}
#sgbt{position:absolute;left:14px;right:14px;bottom:20px;min-height:64px}#sgbt .btn{width:100%;min-height:64px;font-size:24px;animation:sgpop .25s ease-out}.sgx{position:absolute!important;left:14px;top:14px;z-index:3}
.sgorb{position:absolute;width:16px;height:16px;margin:-8px;border-radius:50%;background:#fff;box-shadow:0 0 12px 6px #FFE08A,0 0 34px 16px rgba(255,201,60,.65)}.sgn{position:absolute;left:0;right:0;top:310px;display:flex;justify-content:center;align-items:center;gap:8px;animation:sgpop .35s ease-out}.sgn b{font:800 34px 'Baloo 2';color:#FFC93C}
.sgto{animation:sgglow 1s ease-in-out infinite alternate}@keyframes sgglow{to{filter:drop-shadow(0 0 22px #FFC93C)}}
.sgsc{position:absolute;inset:0;overflow:hidden;animation:sgin .7s ease-out}.sgsc.bye{opacity:0;transition:opacity .5s}@keyframes sgin{from{opacity:0}}.sgsc>*{position:absolute}.sgneb{left:-90px;width:570px;height:380px;background:center/cover no-repeat;animation:sgdrift 14s ease-in-out infinite alternate}@keyframes sgdrift{to{transform:translateX(60px)}}
.sgtw{width:4px;height:4px;border-radius:50%;background:#fff;animation:twk 1.6s ease-in-out infinite alternate}
.sgship{width:54px;height:54px}.sgship.a{width:70px;height:70px;animation:sgvila 6s ease-in-out infinite}.sgship.b{width:62px;height:62px;animation:sgvilb 7s ease-in-out infinite}.sgship.a::after,.sgship.b::after{content:"?";position:absolute;right:-12px;top:-16px;font:800 30px 'Baloo 2';color:#FFC93C}
@keyframes sgvila{0%,100%{transform:rotate(30deg)}25%{transform:translate(70px,-50px) rotate(120deg)}50%{transform:translate(90px,30px) rotate(230deg)}75%{transform:translate(-20px,50px) rotate(310deg)}}@keyframes sgvilb{0%,100%{transform:rotate(-40deg)}30%{transform:translate(-60px,40px) rotate(-150deg)}60%{transform:translate(-30px,-60px) rotate(-250deg)}80%{transform:translate(40px,-20px) rotate(-320deg)}}
.sgpups{display:flex;align-items:flex-end;transform-origin:50% 100%}.sgpups.sad{animation:sgshiv .16s linear infinite alternate;filter:saturate(.6) brightness(.75)}@keyframes sgshiv{from{transform:translateX(-1.5px)}to{transform:translateX(1.5px)}}.sgpups.sad.talk{filter:none}
.sgttl{left:0;right:0;top:215px;text-align:center;font:800 46px/1 'Baloo 2';color:#FFC93C;text-shadow:0 4px 0 #0B0F26,0 0 26px rgba(255,201,60,.6);animation:sgttl 3.6s ease-in-out both}.sgttl small{display:block;font-size:24px;color:#F5F3FF;margin-bottom:6px}@keyframes sgttl{0%{opacity:0;transform:scale(.7)}15%,75%{opacity:1;transform:none}100%{opacity:0;transform:translateY(-30px)}}
.sgluma .sgb{animation:sgwhale 2.4s ease-in-out infinite alternate}.sgluma.talk .sgb{animation-duration:.8s}.sgsc>.sgluma{animation:sgswim 2.2s ease-out}@keyframes sgswim{from{transform:translateX(420px)}}
.sgwait{animation:sgcome 1s ease-out both}@keyframes sgcome{from{opacity:0;transform:scale(0) rotate(-90deg)}}
.sgnotes{left:0;top:0}.sgnotes i{position:absolute;left:44px;top:290px;opacity:0;font:800 34px 'Baloo 2';color:#9FE8FF}.sgnotes i::before{content:"♪"}.sgnotes i:nth-child(even)::before{content:"♫"}.sgnotes.on i{animation:sgnote 2.4s ease-out infinite}.sgnotes i:nth-child(2){animation-delay:.6s!important;--nx:70px}.sgnotes i:nth-child(3){animation-delay:1.2s!important;--nx:20px}.sgnotes i:nth-child(4){animation-delay:1.8s!important;--nx:110px}@keyframes sgnote{0%{opacity:0;transform:scale(.5)}20%{opacity:1}100%{opacity:0;transform:translate(var(--nx,-25px),-170px) rotate(18deg) scale(1.2)}}
.sgbeams{left:0;top:0}.sgbeams path{stroke:#FFE58A;stroke-width:9;stroke-linecap:round;opacity:.6;filter:drop-shadow(0 0 6px #FFC93C)}.sgbeam{stroke-dasharray:1;stroke-dashoffset:1;animation:sgdraw .45s ease-out forwards}@keyframes sgdraw{to{stroke-dashoffset:0}}
.sgpl{transition:filter .5s}.sgpl.on{animation:sgplon .5s ease-out both}@keyframes sgplon{from{filter:brightness(.25) saturate(.3)}60%{transform:scale(1.2)}to{filter:drop-shadow(0 0 10px #FFE58A)}}.sgpl:not(.on){filter:brightness(.4) saturate(.5)}.sgpl.hit{filter:drop-shadow(0 0 14px #FFE58A)}.sgpl.off{filter:brightness(.3) saturate(.4) drop-shadow(0 0 7px #FFC93C)}
.sgpilot{left:205px;top:365px;width:130px;height:162px;animation:sgpop .5s .5s ease-out both}.sgmine{left:120px;top:190px;width:150px;height:150px}
.sgsay.tale{background:linear-gradient(#FFF6DC,#FFE9B8);text-align:center;display:flex;flex-direction:column;justify-content:center}.sgsay.tale::before,.sgsay.sn::before{display:none}.sgsay.tale b{color:#A8402F}.sgsay.sn{outline:0}
#sgbt{display:flex;gap:10px}#sgbt .sgre{width:76px;flex:none;padding:0}#sgbt .btn:not(.sgre){flex:1;width:auto}.sgdots{position:absolute;top:28px;left:0;right:0;display:flex;gap:8px;justify-content:center;pointer-events:none}.sgdots i{width:12px;height:12px;border-radius:50%;background:#3A4590}.sgdots .d{background:#FFC93C}.sgdots .c{background:#3DDCFF;box-shadow:0 0 0 3px rgba(61,220,255,.3)}
.sgblack{inset:0;background:radial-gradient(circle at 50% 42%,#0d1130,#03050f 70%)}.sgpl.out{filter:brightness(.12) saturate(.2)}.sghole{left:180px;top:30px;width:190px;height:190px;animation:sgspin 5s linear infinite}@keyframes sgspin{to{transform:rotate(360deg)}}.sggal{left:46px;top:70px;width:300px;height:300px;opacity:0;filter:blur(14px)}.sggal.on{opacity:1;filter:none;transition:opacity 3.6s ease-in,filter 4.4s ease-out}.sgtilt{transform:rotate(-24deg) scaleY(.56)}.sgtilt svg{display:block;width:100%;animation:sgspin 90s linear infinite reverse}.sgfar{left:232px;top:118px;width:74px;opacity:0;filter:drop-shadow(0 0 8px #FFE58A) drop-shadow(0 0 18px #FFC93C)}.sgfar.on{opacity:1;transition:opacity 1.4s 3s;animation:sgwhale 2.4s ease-in-out infinite alternate}#saga.gal #sgtx{bottom:196px}#saga.gal .sgl{bottom:366px}#saga.gal #sgbt{flex-wrap:wrap}#saga.gal #sgbt .btn:not(.sggo){font-size:19px;padding:0 10px}#sgbt .sgad{display:flex;align-items:center;justify-content:center;gap:8px;order:1}#saga.gal #sgbt .sggo{flex:1 0 100%;line-height:1.15;padding:10px 14px}
.sgmini{width:min(100%,280px);margin:0 auto}.sggrid{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:8px}.sggrid>*{position:relative;display:flex;justify-content:center;align-items:center;min-height:68px;border-radius:16px;background:#0E1433}.sggrid svg{position:absolute;right:4px;bottom:3px}.sggrid .far img{filter:brightness(0) opacity(.45) invert(.35)}.sggrid .cur{outline:3px solid #FFC93C;background:#24306B}.sggrid .cur img+img{position:absolute;right:-2px;bottom:-4px}
.sgway{display:flex;align-items:center;justify-content:center;gap:8px}.sgway i{width:26px;height:26px;border-radius:50%;background:#0E1433;border:3px solid #6C76B8}.sgway i.on{background:#FFC93C;border-color:#fff}.sgway span{position:relative;margin-left:4px;padding-right:22px}.sgway span>:last-child{position:absolute;right:-6px;bottom:-4px}.sgwon{display:flex;justify-content:center;animation:sgglow 1s ease-in-out infinite alternate}
.sgm{left:100px;top:128px}.sgm .sgb{transform-origin:50% 100%}.sga.outm{opacity:0}.inm{animation:sginm .6s ease-out}@keyframes sginm{from{transform:translateY(120px) scale(.3);opacity:0}70%{transform:translateY(-12px) scale(1.08)}}.sga.sgm.dim{scale:1;filter:brightness(.85)}
.sgpaint{left:0;top:0;width:100%;aspect-ratio:780/1688;background:url(art/atl_story_bg.webp) 0 0/300% 100%}.sgpaint.chase{background-position:50% 0;min-height:100%}.sgpaint.lit{background-position:100% 0}.sgpaint-to{position:absolute;left:270px;top:42px}.sgrace{position:absolute;left:0;top:0}.sgfx{position:absolute;background:url(art/atl_story_fx.webp) 0 0/400% 400% no-repeat;pointer-events:none;z-index:4}.sgland{background:#0B0F26}.sgsc:has(.sgpaint),.sgsc:has(.sgland){background:#050B2C}.sgland{inset:0;background:center/cover no-repeat}.sgmud{left:165px;top:356px;width:200px;opacity:0;transform-origin:50% 100%}.sgmud.on{opacity:1}.sgmud .sgb{transform-origin:50% 100%}.sgmud.talk .sgb{animation:sgtalkr .34s ease-in-out infinite alternate}
.sgflee{left:0;top:0;width:150px;offset-path:path("M70 470 C190 590 400 470 335 330 C300 250 350 200 322 128");offset-rotate:0deg;offset-distance:0%}.sgstar{left:0;top:0;width:104px;transform:translate(-18px,388px) scale(.45);filter:drop-shadow(0 0 14px #FFC93C) drop-shadow(0 0 30px #FFC93C)}.sgstar>i{position:absolute;right:52px;top:12px;width:320px;height:80px;background:url(art/atl_story_fx.webp) 0 100%/100% 400%;transform-origin:100% 50%;opacity:0}.sgstar.up .sgo{opacity:0}.sgstar.up .sgc{opacity:1}.sgat{width:0;height:0}.sgsc .sgn{position:absolute}
#bmud{position:absolute;right:0;top:62px;width:108px;z-index:2;transform-origin:50% 100%}#bmud.pal{right:auto;left:2px;top:auto;bottom:38px;width:94px}.gfog{background:linear-gradient(#5B3F8C,#3B2A66)}.gfog svg,.gfog img{animation:sghop .5s ease-out infinite alternate}#bq .ans:has(.gcov){position:relative;overflow:hidden}#bfb .fm{display:none}#bfb.mudin{border:0;padding:12px 14px;gap:12px;font-size:inherit}#bfb.mudin .fm{display:block;flex:none}#bfb.mudin .fo{display:none}#bfb.mudin div>b{display:none}#bfb.mudin p{font-size:17px!important;font-weight:800!important}
.bstar{position:absolute;top:56px;z-index:5;filter:drop-shadow(0 0 22px #FFC93C);animation:bstar 1s cubic-bezier(.2,1.4,.5,1) both,sgglow 1s 1s ease-in-out infinite alternate}@keyframes bstar{from{transform:translateY(60px) scale(.1) rotate(-200deg)}}
.znext{display:flex;align-items:center;justify-content:center;gap:10px;background:#0E1433;border:2px dashed #6C76B8;border-radius:16px;padding:12px;margin-top:10px;color:#C9CEF2}
.pl2.goal::before{content:"";position:absolute;left:50%;top:0;width:150px;height:150px;margin-left:-75px;border-radius:50%;box-shadow:0 0 0 5px #FFC93C,0 0 40px 12px rgba(255,201,60,.55);animation:sgring 1.2s ease-in-out infinite alternate;pointer-events:none}@keyframes sgring{from{transform:scale(.95);opacity:.5}to{transform:scale(1.06)}}
#guide .gmud{position:absolute;right:-8px;bottom:-8px;width:34px}
.agrid .ans:has(.gcov){position:relative;overflow:hidden}.gcov{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;border-radius:20px;z-index:2}.gstar{background:#1E8F5E}.gstar img{animation:sghop .5s ease-out infinite alternate}.gice{background:linear-gradient(135deg,rgba(214,244,255,.93),rgba(127,214,255,.88) 45%,rgba(230,250,255,.95) 60%,rgba(110,200,245,.9))}.gice svg{position:absolute;inset:0;width:100%;height:100%}.gice path{fill:none;stroke:#1C5E8A;stroke-width:3;opacity:0;vector-effect:non-scaling-stroke}.gice[data-c="1"] .c1,.gice[data-c="2"] path{opacity:.9}.gcov.hop{transform:translateY(-130%) rotate(20deg);opacity:0;transition:transform .42s ease-in,opacity .42s}.mudin.gsti{background:#1B3F5E;border-color:#3DDCFF}.agrid:has(.ans) .ans{transition:translate .75s ease-in-out}
@media (prefers-reduced-motion:reduce){.sgttl{display:none}.sghole,.sgtilt svg,.sgfar.on{animation:none!important}.sggal.on,.sgfar.on{transition:none!important}.sga,.sgb,.sgb::before,.sgb::after,.colbig,.cslot.cin,.colcnt,.colleft,.sgto,.sgwon,.bstar,.gfog svg,.gfog img,#bmud .bobb,.sgsay,.sgn,.pl2.goal::before,.sgp,.gstar img{animation:none!important;transition:none!important}.agrid:has(.ans) .ans{transition:none}}
.mudin{display:flex;align-items:center;gap:8px;background:#4A2443;border:2px solid #FF8E9C;border-radius:18px;padding:6px 10px;font-weight:800;font-size:15px;animation:mudin .45s ease-out}.mudin p{flex:1}.mudin.gone{animation:none;opacity:.55}
@keyframes mudin{from{transform:translateX(110%) rotate(8deg)}70%{transform:translateX(-4%)}to{transform:none}}
.popin{animation:popin 1.1s ease-out .5s both}@keyframes popin{0%{opacity:0;transform:translate(-50%,-50%) scale(0)}50%{opacity:1;transform:translate(-50%,-50%) scale(3)}100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
.qrow{display:grid;grid-template-columns:1fr 1fr;gap:8px;margin:8px 14px}.qrow .qbar{margin:0;padding:9px 10px;gap:8px;line-height:1.2}.qrow b{font-size:14px}.qbar.ep{border:2px solid #B07CFF;background:#2c2160}
.ffield{position:relative;flex:1;min-height:0;overflow:hidden;margin-top:8px;touch-action:none;cursor:pointer;outline:none}
#fship{position:absolute;left:0;top:0;width:76px;height:76px;pointer-events:none;z-index:3}
.fshot{position:absolute;left:0;top:0;width:10px;height:34px;border-radius:6px;background:#fff;box-shadow:0 0 12px 4px #3DDCFF;pointer-events:none}
.mrock.fgate{height:68px;margin-left:0;transform:translateX(-50%);border-radius:18px;border:4px solid #3DDCFF;background:rgba(61,220,255,.2);box-shadow:0 0 16px rgba(61,220,255,.6);padding:0;color:#fff;text-shadow:0 2px 4px #000}
.mrock.fgate.no{transform:translateX(-50%);opacity:.35;border-color:#FF5A6E;background:rgba(255,90,110,.25)}
.mrock.fbub{width:84px;height:84px;margin-left:-42px;border-radius:50%;border:4px solid #FF9EDB;background:radial-gradient(circle at 35% 30%,rgba(255,255,255,.55),rgba(176,124,255,.35) 60%);padding:0;color:#fff;text-shadow:0 2px 4px #000}
.mrock .w1,.mrock .w2{font-size:15px;background:#0B0F26d9;color:#fff;text-shadow:none;border-radius:8px;padding:2px 6px}.mrock .w2{font-size:11px;padding:2px 3px}
.qfig svg{height:108px;width:auto}
@media (max-width:760px){#note{display:none}}
@media (prefers-reduced-motion:reduce){*{animation:none!important;transition:none!important}}
.hands{display:flex;flex-direction:column;align-items:center;gap:8px;width:100%;outline:none;touch-action:none;user-select:none;-webkit-user-select:none}
.hrow{display:flex;gap:10px;align-items:center;justify-content:center;flex-wrap:wrap}
.hzb{min-width:56px;min-height:50px;padding:4px 10px;border-radius:16px;background:#24306B;border:3px solid #3A4590;font:800 20px "Baloo 2",sans-serif;color:var(--ink);display:flex;align-items:center;justify-content:center;gap:4px;flex-wrap:wrap}
.hzb:disabled{opacity:.45}.hands .recs .hzb:disabled{opacity:1}
.ans.hgo{width:100%;height:58px;flex:none;background:var(--gold);border-color:var(--gold);color:var(--deep);font-size:24px}.ans.hgo:disabled{opacity:.45}.ans.hgo.ok{background:var(--green);border-color:var(--green);opacity:1}
.hold{display:flex;flex-wrap:wrap;gap:4px;align-content:flex-start;justify-content:center;align-items:center;width:100%;min-height:112px;border-radius:16px;border:3px dashed #3A4590;background:var(--deep);padding:8px}
.crate{display:inline-flex;align-items:center;justify-content:center;width:34px;height:28px;border-radius:6px;background:#FF8A3D;border:2px solid #C25A16;color:#0B0F26;font:800 14px "Baloo 2",sans-serif}.crate.big{width:46px;height:34px;background:#B07CFF;border-color:#7A45D6}
.nline{position:relative;width:100%;height:124px;touch-action:none;cursor:pointer}.nline .nl{position:absolute;left:3%;right:3%;top:88px;height:6px;border-radius:3px;background:#3DDCFF}
.nline>i{position:absolute;top:84px;width:2px;height:14px;margin-left:-1px;background:#9FE8FF}.nline>i.b{height:20px;width:4px;margin-left:-2px;top:81px}.nline em{position:absolute;top:19px;left:50%;transform:translateX(-50%);font:800 14px Nunito,sans-serif}
.nline .from{width:14px!important;height:14px!important;top:84px;margin-left:-7px;border-radius:50%;background:#FFC93C}
.nline .mk{position:absolute;bottom:38px;transform:translateX(-50%);display:flex;flex-direction:column-reverse;align-items:center;pointer-events:none}.nline .mk b{background:#FFC93C;color:#0B0F26;border-radius:10px;padding:0 8px;font:800 18px "Baloo 2",sans-serif}.nline .mk.ex b{background:#39D98A}
.rgrid{position:relative;border-radius:6px;background-color:#0B0F26;background-image:linear-gradient(#2A3470 1px,transparent 1px),linear-gradient(90deg,#2A3470 1px,transparent 1px);cursor:pointer;touch-action:none;outline:2px solid #2A3470}.rgrid>div{position:relative;background-image:linear-gradient(#0B0F2688 2px,transparent 2px),linear-gradient(90deg,#0B0F2688 2px,transparent 2px);border-radius:4px}.rgrid u{position:absolute;right:-13px;bottom:-13px;width:26px;height:26px;border-radius:50%;background:#fff;border:5px solid #FFC93C}
.pile{display:flex;flex-wrap:wrap;gap:3px;justify-content:center;min-height:52px;width:100%;align-content:center}.recs{display:flex;flex-wrap:wrap;gap:6px;justify-content:center;width:100%}.recs .hzb{flex-direction:column;flex-wrap:nowrap;padding:4px;min-width:0;justify-content:flex-start}.got{display:flex;flex-wrap:wrap;gap:1px;justify-content:center;min-height:20px;max-width:104px}
.packs{display:flex;flex-wrap:wrap;gap:6px;justify-content:center;min-height:60px}.packs>span{display:flex;flex-direction:column;align-items:center;background:#24306B;border-radius:10px;padding:3px 5px;max-width:64px}
.dots{display:flex;flex-wrap:wrap;gap:5px;justify-content:center}.dots .hzb{min-width:0;min-height:0;width:43px;height:43px;padding:0}
.fbar{display:flex;width:100%;height:44px;border-radius:10px;overflow:hidden;border:3px solid #F5F3FF}.fbar i{flex:1;border-right:2px solid #F5F3FF}.fbar i:last-child{border:0}#hzf{cursor:pointer;touch-action:none}
.hold:has(.icell),.pile:has(.icell),.got:has(.icell){display:grid;grid-template-rows:repeat(2,auto);grid-auto-flow:column;grid-auto-columns:max-content;justify-content:center;align-content:center;gap:4px}.got:has(.icell){gap:2px;max-width:none}.hold:has(.icell:nth-of-type(19))>.icell,.pile:has(.icell:nth-of-type(19))>.icell{width:16px;height:16px}
.petb{position:absolute;right:6px;top:-26px;z-index:3;pointer-events:none}.petb.joy{animation:pjoy .5s ease-in-out 2}@keyframes pjoy{50%{transform:translateY(-22px) rotate(8deg)}}
.qfig svg{max-width:100%}
.ans.tiny{font-size:20px;height:62px}
#hroom{position:relative;flex:none;height:440px;overflow-x:auto;overflow-y:hidden;scrollbar-width:none}#hroom::-webkit-scrollbar{display:none}#hr{position:relative;overflow:hidden}
.hthing,.hwho,.hball{position:absolute;transform:translate(-50%,-100%);padding:0;background:none}.hthing{touch-action:none;cursor:grab;filter:drop-shadow(0 6px 5px rgba(0,0,0,.45))}.hthing.lift{filter:drop-shadow(0 16px 10px rgba(0,0,0,.6));cursor:grabbing}
.hwho>*{animation:wbob 1.8s ease-in-out infinite}#hpet{scale:var(--fl,1) 1}
#hglow{position:absolute;inset:0;pointer-events:none;z-index:900}.hball{width:26px;height:26px;border-radius:50%;background:radial-gradient(circle at 35% 30%,#fff,#FF5A6E 45%,#B83549)}
.hup{position:absolute;transform:translate(-50%,0);z-index:950;pointer-events:none;animation:hup 1.2s ease-out both}@keyframes hup{0%{opacity:0;translate:0 14px}25%{opacity:1}100%{opacity:0;translate:0 -56px}}
.btn.hb{min-height:50px;font-size:15px;padding:0 6px}.btn:disabled{opacity:.5}
.wpet{pointer-events:none;position:absolute;transform:translate(-50%,-90%)}
.mcard.up span{padding:3px 2px;max-width:96%;overflow-wrap:anywhere;font-size:15px}.mcard.up.q span{font-size:14px}
.mudfly{position:absolute;left:0;top:0;width:120px;height:100px;z-index:12;pointer-events:none}.mudon .agrid .ans{position:relative;z-index:14}
.mudfly i{position:absolute;left:46px;top:0;font:800 24px 'Baloo 2',sans-serif;color:#FFE58A;text-shadow:0 2px 4px #0B0F26,0 0 3px #0B0F26;opacity:0;animation:hihi 2s ease-out infinite}.mudfly i::before{content:"HI"}.mudfly i:nth-of-type(even)::before{content:"HA"}.mudfly i:nth-of-type(2){animation-delay:.5s;--hx:46px}.mudfly i:nth-of-type(3){animation-delay:1s;--hx:-20px}.mudfly i:nth-of-type(4){animation-delay:1.5s;--hx:24px}
@keyframes hihi{0%{opacity:0;transform:translate(0,12px) scale(.5)}20%{opacity:1}100%{opacity:0;transform:translate(var(--hx,-46px),-54px) scale(1.25) rotate(14deg)}}
.mudr .agrid{min-height:204px}.mudr .agrid .ans.rfly{position:absolute;left:0;top:0;z-index:20;width:max-content;min-width:92px;max-width:180px;height:auto;min-height:72px;padding:4px 14px;font-size:30px!important;animation:none!important;rotate:none!important;touch-action:none;will-change:transform}.mudr .ans.rfly.upp{text-decoration:underline;text-underline-offset:5px}.mudr .ans.rfly.no{opacity:.55}.mudr .ans.rfly .dts i{background:#0B0F26}
.gfl{z-index:19;height:120px}.gfl i::before{content:"HI"!important}.gfl i:nth-of-type(even)::before{content:"HI HI"!important}.scr.bus{z-index:0}.scr.bus::before{content:"";position:absolute;inset:0;z-index:-1;pointer-events:none;background:radial-gradient(circle at 50% 45%,transparent 20%,var(--bus))}.bus-star{--bus:rgba(20,110,70,.8)}.bus-twi{--bus:rgba(110,30,130,.8)}.bus-ice{--bus:rgba(90,180,235,.75)}.bus-magma{--bus:rgba(190,50,10,.8)}.bus-nimbus{--bus:rgba(70,60,190,.8)}.bus-zuzu{--bus:rgba(200,70,110,.75)}.busfx{position:absolute;inset:0;overflow:hidden;pointer-events:none;z-index:11}.busfx u{position:absolute;display:block;text-decoration:none}.busfx .sn{top:-20px;border-radius:50%;background:#fff;animation:bsnow linear infinite}@keyframes bsnow{to{transform:translate(40px,900px)}}.busfx .em{bottom:-20px;border-radius:50%;background:radial-gradient(#FFE58A,#FF7A1F 60%,transparent 72%);animation:bemb linear infinite}.busfx .bb{bottom:-60px;border-radius:50%;border:2px solid rgba(255,255,255,.7);background:radial-gradient(circle at 30% 25%,rgba(255,255,255,.7),rgba(160,170,255,.15) 40%);animation:bemb linear infinite}@keyframes bemb{to{transform:translate(26px,-960px)}}.gfly .crr{position:absolute;pointer-events:none;left:50%;top:100%;transform:translate(-50%,-12px)}.gfly .gcov{border-radius:18px}.bus-nimbus .ans.rfly::after{content:"";position:absolute;left:50%;top:50%;width:calc(100% + 34px);aspect-ratio:1;transform:translate(-50%,-50%);border-radius:50%;border:3px solid rgba(255,255,255,.85);background:radial-gradient(circle at 28% 22%,rgba(255,255,255,.75),rgba(190,200,255,.12) 32%,transparent 60%);pointer-events:none}.bus-magma .ans.rfly{box-shadow:0 0 0 5px #FF7A1F,0 0 26px 8px rgba(255,120,30,.8)!important}.gfl.st>div{animation:none}
.rhole{position:absolute;left:0;top:0;width:150px;height:150px;z-index:18;opacity:0;pointer-events:none}.mudr .back,.mudr .muteBtn,.mudr .trow .btn{z-index:30}
/* ===== new child-friendly UI (2026-12-26, sketches "Barnvänligt UI och bränslemätare"); parent area can switch back ===== */
@keyframes fglow{from{opacity:.55}to{opacity:1}}.pulse{animation:fglow 1.2s ease-in-out infinite alternate}
@keyframes fcell{0%{transform:translate(0,0) scale(1);opacity:1}100%{transform:translate(var(--dx),var(--dy)) scale(.4);opacity:0}}
.fcell{position:absolute;z-index:60;width:30px;height:14px;border-radius:5px;background:#3DDCFF;border:2px solid #0B0F26;animation:fcell .8s ease-in forwards;pointer-events:none}
.fuelG{height:64px;display:flex;align-items:center;gap:8px;padding:0 12px 0 10px;border-radius:20px;background:#1B2457;border:3px solid #FFC93C;color:#F5F3FF;flex:none}
.fuelG.zz{border-color:#6C76B8}
.fuelG .cells{display:flex;flex-direction:column;gap:3px}.fuelG .cells i{display:block;width:28px;height:11px;border-radius:4px;background:#2A356F;border:2px solid #0B0F26}.fuelG .cells i.on{background:#3DDCFF}
.nui .hud{padding:14px 14px 0;gap:8px;min-height:78px}
.nui .hud .av{width:60px;height:60px;border-width:4px}
.nui .hud .chip.gc{height:52px;font:800 24px 'Baloo 2';padding:0 14px 0 8px;border:3px solid #2E3A7A;background:#1B2457}.nui .hud .chip.gc img,.nui .hud .chip.gc svg{width:34px;height:34px}
.nui .hud .rkw .xpw,.nui .hud .rkw>:not(.av){display:none}
.obub{display:flex;align-items:flex-end;gap:6px;margin:6px 12px 4px}
.obub .bt{flex-grow:1;background:#F5F3FF;color:#0B0F26;border-radius:22px 22px 22px 6px;padding:8px 8px 8px 14px;display:flex;align-items:center;gap:10px}
.obub p{margin:0;font:800 18px/1.15 'Baloo 2';flex-grow:1}
.lis{width:50px;height:50px;border-radius:50%;background:#3DDCFF;border:3px solid #0B0F26;display:flex;align-items:center;justify-content:center;flex:none}
.pl2 .psym{position:absolute;left:50%;transform:translate(-50%,-50%);font:800 54px/1 'Baloo 2';color:#F5F3FF;text-shadow:0 4px 0 #0B0F26,0 0 12px rgba(0,0,0,.6);pointer-events:none}
.pl2 .pchk{position:absolute;width:36px;height:36px;border-radius:50%;background:#39D98A;border:4px solid #0B0F26;display:flex;align-items:center;justify-content:center;pointer-events:none}
.nui nav.tabs{height:104px;background:#1B2457;border-top:3px solid #2E3A7A;padding:8px 8px 16px;gap:6px;font:800 17px 'Baloo 2'}
.nui nav.tabs button{border-radius:20px;color:#F5F3FF;gap:2px}.nui nav.tabs button svg{width:32px;height:32px}
.nui nav.tabs button.on{background:#FFC93C;color:#0B0F26}
.np .phead{height:230px}
.np .back{width:60px;height:60px;background:#F5F3FF;border:4px solid #0B0F26;color:#0B0F26;top:14px;left:14px}
.np .psb{position:absolute;left:16px;bottom:14px;width:76px;height:76px;border-radius:50%;border:4px solid #0B0F26;font:800 58px/68px 'Baloo 2';text-align:center;color:#0B0F26}
.np .pnm{position:absolute;left:104px;bottom:20px;font:800 26px/1 'Baloo 2';color:#fff;text-shadow:0 3px 8px rgba(0,0,0,.85);max-width:160px}
.np .bigw{display:flex;align-items:center;gap:14px;border-radius:28px;padding:10px 14px;color:#F5F3FF;text-align:left;width:100%}
.np .box2{background:#1B2457;border-radius:28px;padding:12px 14px}
.np .box2 h2{margin:0 0 8px;font:800 21px 'Baloo 2'}
.mpath{display:flex;align-items:flex-start}.mpath .ln{flex-grow:1;height:6px;background:#2E3A7A;margin-top:24px}.mpath .ln.on{background:#FFC93C}
.mst{display:flex;flex-direction:column;align-items:center;gap:3px;flex:none;width:54px}
.mdot{width:52px;height:52px;border-radius:50%;background:#2A356F;border:4px solid #0B0F26;color:#8F96C7;font:800 24px/1 'Baloo 2';display:flex;align-items:center;justify-content:center;padding:0}
.mdot.done{background:#FFC93C;color:#0B0F26}.mdot.opt{background:#24306B;color:#C9CBEA;border-style:dashed;border-color:#6C76B8}
.mst.cur{width:64px}.mst.cur .mdot{width:64px;height:64px;margin-top:-6px;background:#3DDCFF;border:5px solid #F5F3FF;color:#0B0F26;font-size:30px;box-shadow:0 0 0 6px rgba(61,220,255,.25)}
.mst .ms{display:flex;gap:0;height:14px}.mst .ms img,.mst .ms svg{width:12px!important;height:12px!important}
.np .mis.cur{position:absolute;width:1px;height:1px;overflow:hidden;clip:rect(0 0 0 0)}
.gbtn{background:#0E1433;border:3px solid #2E3A7A;border-radius:22px;padding:6px;height:92px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2px;color:#F5F3FF;font:800 13px 'Baloo 2'}
.lvb{position:relative;width:64px;height:64px;border-radius:50%;border:4px solid transparent;padding:0;display:flex;align-items:center;justify-content:center;opacity:.55}.lvb.on{border-color:#F5F3FF;opacity:1}
.nui .tpills{display:flex;gap:6px;flex-grow:1}.nui .tpills i{flex-grow:1;height:16px;border-radius:999px;background:#3A4890;border:2px solid #0B0F26}
.nui .tpills i.d{background:#FFC93C}.nui .tpills i.c{background:#3DDCFF}
.nui .ans{height:auto;min-height:96px;border-radius:26px;background:#F5F3FF;border:4px solid #0B0F26;box-shadow:0 6px 0 #8F96C7;color:#0B0F26;font-size:46px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px;line-height:1}
/* a tint per place on the screen; no green or red, they mean right and wrong */
.nui .ans:nth-child(4n+1){background:#CDE9FF;box-shadow:0 6px 0 #6FA9D6}.nui .ans:nth-child(4n+2){background:#FFE9A8;box-shadow:0 6px 0 #D3A93A}.nui .ans:nth-child(4n+3){background:#E1D4FF;box-shadow:0 6px 0 #9C83D6}.nui .ans:nth-child(4n){background:#FFD6B8;box-shadow:0 6px 0 #D9925C}
.nui .ans .dts{display:flex;flex-wrap:wrap;justify-content:center;gap:4px;max-width:110px}.nui .ans .dts i{width:12px;height:12px;border-radius:50%;background:#D4501A}
.nui .ans.ok{background:#39D98A;border-color:#0B0F26;color:#0B0F26}.nui .ans.no{background:#4A2443;border-color:#FF5A6E;color:#ffb3bd;box-shadow:none}
.nui .ans.tiny{font-size:22px;min-height:70px}
.nui .ans.hgo{min-height:60px;background:#FFC93C;color:#0B0F26}
.nui .tq{background:#F5F3FF;color:#0B0F26}.nui .tq .eq{color:#0B0F26}
.fsl{display:flex;flex-direction:column;gap:14px}
.fsl .opt2{display:grid;grid-template-columns:1fr 1fr;gap:10px}
.fsl .opt2 button{display:flex;flex-direction:column;align-items:center;gap:6px;border-radius:26px;padding:12px 8px;color:#F5F3FF;font:800 20px/1.1 'Baloo 2'}
.fsl .opt2 button span{font:700 13px/1.3 Nunito}
@media (prefers-reduced-motion: reduce){.pulse{animation:none}.fcell{animation-duration:.01s}}
.agegrid{grid-template-columns:repeat(5,minmax(0,1fr))!important}
#ghand{position:absolute;z-index:80;pointer-events:none;transition:left .35s,top .35s;filter:drop-shadow(0 4px 6px rgba(0,0,0,.5))}#ghand.beck{animation:beck .9s ease-in-out infinite}@keyframes beck{50%{transform:translateY(12px)}}
#dmw{display:contents}#dmw.dmon{display:flex;flex-direction:column;align-items:center;gap:8px;width:100%}
.drow{display:grid;grid-template-columns:repeat(5,40px);gap:6px;justify-content:center}.drow:has(>:nth-child(11)){grid-template-columns:repeat(10,26px);gap:4px}
.dd{height:0;padding-bottom:100%;transition:all .25s;position:relative;box-sizing:border-box}.dd svg{position:absolute;inset:0;width:100%;height:100%;fill:var(--c);stroke:#0B0F26;stroke-width:1;stroke-linejoin:round;transition:fill .25s}.dd.e svg{fill:transparent;stroke:#6C76B8;stroke-width:1.4}.dd.x{opacity:.25;transform:scale(.7)}.dd.glow{filter:drop-shadow(0 0 2px #fff) drop-shadow(0 0 4px #fff)}
.dn{font:800 30px/1 "Baloo 2",sans-serif;color:#FFC93C;min-height:30px}.dn.pop{animation:dpop .3s}@keyframes dpop{50%{transform:scale(1.4)}}
.djump{display:flex;flex-wrap:wrap;gap:6px 4px;align-items:center;justify-content:center}.djump span{min-width:44px;height:40px;padding:0 8px;border-radius:12px;background:#24306B;font:800 20px/40px "Baloo 2",sans-serif;text-align:center;opacity:.35}.djump em{font:800 15px Nunito,sans-serif;color:#FFC93C;opacity:.25}.djump .on{opacity:1}.djump span.on{background:#3A4590}
.dgr{display:flex;flex-wrap:wrap;gap:6px;justify-content:center;width:100%}.dg{display:flex;flex-direction:column;align-items:center;gap:3px;min-width:58px;max-width:96px;padding:6px;border-radius:12px;background:#24306B;border:3px solid transparent;transition:all .25s}.dg>span{display:flex;flex-wrap:wrap;gap:2px;justify-content:center;min-height:18px;max-width:78px}.dg.on{border-color:#FFC93C}
.dmk{fill:#FFC93C;opacity:0;transition:opacity .2s}.dmk.on{opacity:.85}rect.dmk.on{opacity:.5}
.first{align-items:center}.fsay{display:flex;align-items:center;gap:10px;padding:0 20px;margin-top:92px}.fsay h1{background:#F5F3FF;color:#0B0F26;border-radius:18px;padding:12px 16px;font:800 21px/1.2 "Baloo 2",sans-serif}#fpl{position:absolute;left:80px;top:215px;width:230px;height:230px;border:0;background:none;padding:0;cursor:pointer;z-index:2}#fsh{position:absolute;left:0;top:0;width:120px;height:120px;pointer-events:none;z-index:3}
.first{position:absolute!important;inset:0}.fsay{padding-right:76px!important}.first .muteBtn{z-index:3}
#dpile{flex-wrap:wrap;max-width:100%}#dmw.dmon{gap:6px;min-width:0}
#dpile{min-height:36px}#dmw:has(#dpile)~.eq,#dmw:has(.dgr)~.eq{display:none}
.btn.hpulse{animation:hpulse 1.2s ease-in-out infinite}@keyframes hpulse{50%{box-shadow:0 0 0 6px rgba(255,201,60,.45)}}
#dmv{display:contents}#dmw.dmon~#dmv{display:none}
.vh{position:absolute!important;width:1px;height:1px;overflow:hidden;clip-path:inset(50%);white-space:nowrap;padding:0!important;min-width:0!important}
.opic{flex:none;display:block}.eq:has(.eqh){position:absolute;width:1px;height:1px;overflow:hidden;clip-path:inset(50%)}
.ssy{width:.8em;height:.8em;vertical-align:-.06em;overflow:visible}
.ntr{display:flex;gap:6px;justify-content:center;flex-wrap:wrap}.ntr b{min-width:46px;height:46px;padding:0 6px;border-radius:12px;background:#24306B;font:800 22px/46px "Baloo 2",sans-serif;text-align:center}.ntr b.hq{background:none;box-shadow:inset 0 0 0 3px #FFC93C;color:#FFC93C}
.clk{position:relative;display:inline-block;line-height:0;touch-action:none}.clk b{position:absolute;transform:translate(-50%,-50%);font:800 14px/1 "Baloo 2",sans-serif;color:#0B0F26;pointer-events:none}#hzc{cursor:pointer}#hzc b{font-size:19px}.clk2{display:flex;gap:14px;align-items:center}
.qfig .clk b,.bfig .clk b{font-size:11px}.ch-m,.ch-h{transition:opacity .2s}.dmon .clk.sh .ch-m,.dmon .clk.sm .ch-h{opacity:.15}
.rul{position:relative;line-height:0}.rul b{position:absolute;top:46px;transform:translate(-50%,-50%);font:800 14px/1 "Baloo 2",sans-serif;color:#0B0F26}.qfig .rul svg{height:62px}
.srow{display:flex;gap:5px;justify-content:center;flex-wrap:wrap;width:100%}.srow span{min-width:42px;height:48px;padding:0 5px;border-radius:12px;background:#24306B;display:flex;align-items:center;justify-content:center;font:800 21px "Baloo 2",sans-serif;position:relative}.srow span.e{background:none;box-shadow:inset 0 0 0 2px #FFC93C}.srow span.n{box-shadow:inset 0 0 0 2px #39D98A}
.srow.many{gap:3px}.srow.many span{min-width:0;width:32px;padding:0}.srow.many .opic{width:26px;height:26px}
.rprog{display:flex;flex-wrap:wrap;gap:4px;justify-content:center;min-height:38px;width:100%}.rprog i{height:38px;min-width:36px;padding:0 4px;border-radius:10px;background:#F5F3FF;color:#0B0F26;display:flex;align-items:center;justify-content:center;font-style:normal;position:relative}.rprog i.e{background:none;box-shadow:inset 0 0 0 2px #FFC93C}.rprog i.on{box-shadow:0 0 0 3px #FFC93C}.rprog b{font:800 16px "Baloo 2",sans-serif}
.hrow.rbtn{gap:7px;flex-wrap:nowrap}.rbtn .hzb{min-width:52px;padding:4px 6px}#rbt,.rdir{transition:transform .3s ease-in-out}
.len{position:absolute;height:16px;top:62px;border-radius:4px;background:#FF5A6E;border:2px solid #0B0F26}
.qfig:has(.rfig){max-height:150px!important}.qfig svg.rfig{height:140px}.bfig svg.rfig{max-height:150px!important;height:auto;width:auto}
.saga summary,.fold>summary{display:flex;align-items:center;gap:8px;min-height:48px;cursor:pointer;list-style:none;font-weight:800}
.saga summary::-webkit-details-marker,.fold>summary::-webkit-details-marker{display:none}
.saga summary::after,.fold>summary::after{content:"";width:9px;height:9px;border-right:3px solid currentColor;border-bottom:3px solid currentColor;transform:rotate(45deg);margin:0 4px 4px;flex:none}
.saga[open]>summary::after,.fold[open]>summary::after{transform:rotate(-135deg);margin-bottom:-4px}
.fold:not(.in){display:flex;flex-direction:column;gap:14px}
.fold:not(.in)>summary{background:#fff;border-radius:20px;padding:12px 16px;justify-content:space-between;font-size:17px}
.fold:not(.in)[open]>summary{margin-bottom:14px}
.fold:not(.in)>.box{margin-bottom:14px}
.pcards{display:grid;grid-template-columns:1fr 1fr;gap:12px}.pcards button{background:#fff;color:#14182f;border:0;border-radius:20px;padding:14px;min-height:132px;display:flex;flex-direction:column;align-items:flex-start;gap:4px;text-align:left;box-shadow:0 2px 0 #d6d8ef;cursor:pointer}.pcards svg{color:#14182f;margin-bottom:2px}.pcards button:nth-child(1){background:#CFF3DC;box-shadow:0 3px 0 #8CCBA3}.pcards button:nth-child(2){background:#CDE9FF;box-shadow:0 3px 0 #87B9DF}.pcards button:nth-child(3){background:#FFE9A8;box-shadow:0 3px 0 #DDBB5A}.pcards button:nth-child(4){background:#E1D4FF;box-shadow:0 3px 0 #AE98DF}.pcards button:nth-child(5){background:#FFD6B8;box-shadow:0 3px 0 #DFA377}.pcards button:nth-child(6){background:#FFD3E2;box-shadow:0 3px 0 #DF94B0}.pcards button:nth-child(7){background:#C6F0EF;box-shadow:0 3px 0 #7FC2C0}.pcards button:nth-child(8){background:#D9DDF7;box-shadow:0 3px 0 #9BA3D6}.pcards b{font:800 18px/1.15 'Baloo 2'}.pcards span{font-size:14px;line-height:1.3;font-weight:600;color:#363b66}
.lvc{display:flex;flex-direction:column;align-items:stretch;gap:8px;width:100%;text-align:left;border:3px solid transparent;border-radius:18px;padding:12px 14px;color:#14182f;cursor:pointer}.lv0{background:#DDF6E6}.lv1{background:#FFF0C2}.lv2{background:#FFDDE1}.lvc[aria-pressed=true]{border-color:#14182f}
.lvh{display:flex;align-items:center;gap:8px}.lvh b{font:800 21px/1 'Baloo 2'}.lvs{display:flex;background:#14182f;border-radius:999px;padding:3px 8px}.lvh em{margin-left:auto;font:800 14px/1 Nunito;border:2px solid #14182f;border-radius:999px;padding:6px 12px}.lvc[aria-pressed=true] em{background:#14182f;color:#fff}
.lvt{font-weight:700;font-size:15px;line-height:1.3}.lve{display:flex;flex-wrap:wrap;gap:8px}.lve i{font:800 19px/1 'Baloo 2';background:#fff;border-radius:12px;padding:9px 12px;white-space:nowrap}.lvl{display:flex;flex-direction:column;gap:3px;font-size:14px;line-height:1.35}.lvl>span{padding-left:14px;position:relative}.lvl>span::before{content:"";position:absolute;left:2px;top:7px;width:5px;height:5px;border-radius:50%;background:#14182f}
.stp{border-top:1px solid #E3E4F7}.stp summary{display:flex;align-items:center;gap:12px;min-height:56px;padding:6px 0;cursor:pointer;list-style:none}.stp summary::-webkit-details-marker{display:none}.stp summary::after{content:"";flex:none;width:8px;height:8px;border-right:3px solid #4a5080;border-bottom:3px solid #4a5080;transform:rotate(45deg);margin:0 6px 4px}.stp[open] summary::after{transform:rotate(-135deg);margin-bottom:-4px}.stp summary b,.stp summary .small{display:block}.sts{flex:none;width:36px;height:36px;border-radius:50%;background:#E3E4F7;display:flex;align-items:center;justify-content:center;font-weight:800}
.stp ol{margin:0 0 12px;padding:0;list-style:none;counter-reset:s;display:flex;flex-direction:column;gap:4px}.stp li{counter-increment:s;display:flex;align-items:center;gap:10px;padding:7px 10px;border-radius:12px;font-size:15px}.stp li::before{content:counter(s);font-weight:800;width:18px}.stp li em{margin-left:auto;font:800 13px/1 Nunito}.stp li.c{background:#CDE9FF;font-weight:800}.stp li.d em{color:#1B7A48}
.pcards .pc-test.pc-test{background:#14182f;color:#fff;box-shadow:0 3px 0 #6C76B8}.pcards .pc-test svg,.pcards .pc-test span{color:#C9CBEA}
.ptabs{display:grid;grid-template-columns:1fr 1fr;gap:10px}.ptabs button{border:3px solid transparent;border-radius:16px;min-height:60px;padding:8px 12px;display:flex;align-items:center;justify-content:space-between;gap:8px;text-align:left;color:#14182f;font:800 16px/1.15 'Baloo 2';cursor:pointer}.ptabs button i{flex:none;font:800 13px/22px Nunito;min-width:22px;text-align:center;border-radius:11px;background:#ffffffb0}.ptabs button[aria-pressed=true]{border-color:#14182f}
.ptool{display:flex;align-items:center;gap:12px;width:100%;min-height:64px;padding:10px 0;border:0;border-top:1px solid #E3E4F7;background:none;color:#14182f;text-align:left;cursor:pointer}.ptool>span{flex:1}.ptool b{display:block;font-size:16px}.ptool small{display:block;font-size:14px;line-height:1.3;color:#4a5080}.ptool::after{content:"";flex:none;width:9px;height:9px;border-right:3px solid #4a5080;border-top:3px solid #4a5080;transform:rotate(45deg);margin-right:6px}.ptool:disabled{opacity:.5;cursor:default}.ptool:disabled::after{display:none}.ptool.bad b{color:#B3263A}
.pback{align-self:flex-start;flex:none;display:flex;align-items:center;gap:8px;min-height:48px;padding:0 20px 0 14px;border:0;border-radius:16px;background:#C62839;color:#fff;font:800 18px/1 'Baloo 2';cursor:pointer}
.fold.in>summary{color:#3f4aa8;font-size:14px}
.seg{display:flex;background:#E3E4F7;border-radius:14px;padding:3px}
.seg button{min-height:42px;padding:0 12px;border-radius:11px;font-weight:800;font-size:14px;color:#14182f}
.seg button[aria-pressed=true]{background:#fff;box-shadow:0 1px 3px rgba(20,24,47,.25)}
.wk7{position:absolute;inset:0 0 0 8.125%;display:grid;grid-template-columns:repeat(7,1fr)}
.wk7 button{background:none;border-radius:10px}
.wk7 button:hover{background:rgba(74,86,201,.08)}
.wtab{width:100%;border-collapse:collapse;font-size:15px}
.wtab th{text-align:right;font-size:13px;color:#4a5080;font-weight:700;padding:4px 0}
.wtab td{text-align:right;padding:8px 0;border-top:1px solid #E3E4F7;font-variant-numeric:tabular-nums}
.wtab th:first-child,.wtab td:first-child{text-align:left}
.wtab td:first-child{font-weight:700}.wtab td:first-child::first-letter{text-transform:uppercase}
#guide{position:absolute;left:0;top:0;width:68px;height:68px;border-radius:50%;background:#FFC93C;border:4px solid #0B0F26;display:flex;align-items:center;justify-content:center;z-index:5;padding:0;box-shadow:0 0 0 4px rgba(255,201,60,.35)}
#guide[hidden]{display:none}
#guide i{position:absolute;inset:-4px;transform:rotate(var(--ga,0deg))}
#guide i::after{content:"";position:absolute;right:-17px;top:50%;margin-top:-14px;border:14px solid transparent;border-left:17px solid #FFC93C;border-right:0}
.vbtns .btn[data-act] svg{vertical-align:-5px;margin-right:6px}.vbtns .btn[data-act=scan],.vbtns .btn[data-act=jump],.vbtns .btn[data-act=news]{padding:0 12px}
.nui .agrid{flex:1 1 auto;max-height:400px;grid-auto-rows:1fr}
.tight{gap:8px!important;padding-bottom:14px!important}.tight .fb{min-height:0;padding:8px 14px}.tight .qcard{padding:10px 14px!important}
.qtop{display:flex;flex-direction:column;gap:6px;min-height:52px;padding-right:62px;justify-content:center}.qtxt{font-size:21px;line-height:1.3;font-weight:700}
.nui .ans .dts{max-width:none;display:grid;grid-template-columns:repeat(5,auto)}
.nui nav.tabs{grid-template-columns:repeat(3,minmax(0,1fr))}nav.tabs button{position:relative}.nbad{position:absolute;right:16px;top:2px;background:#FF5A6E;border-radius:50%;width:34px;height:34px;display:flex;align-items:center;justify-content:center}
#miniB{position:absolute;right:10px;top:8px;padding:0;background:none;z-index:4}#miniB #mini{position:static;display:block}
.nui .qrow{grid-template-columns:minmax(0,1fr) 84px}.qbar.qch{flex-direction:column;align-items:center;justify-content:center;gap:4px}.qdots{display:flex;gap:4px}.qdots i{width:9px;height:9px;border-radius:50%;background:#3A4590}.qdots i.on{background:#39D98A}
.jgrid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:8px;max-height:52vh;overflow:auto}.jgrid button{background:#0E1433;border-radius:18px;padding:8px 4px;display:flex;flex-direction:column;align-items:center;gap:4px}.jgrid b{font:800 13px 'Baloo 2'}
.two2,.tiles{display:grid;grid-template-columns:1fr 1fr;gap:12px}.two2 button,.tiles button{background:#1B2457;border:4px solid #2E3A7A;border-radius:24px;padding:12px 8px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:6px;min-height:138px}.two2 b,.tiles b{font:800 18px/1.1 'Baloo 2'}.tiles button>span{width:110px;height:84px;display:flex;align-items:center;justify-content:center}.tiles .ship{width:84px;height:84px}
.np .box2 .btn{margin-top:12px}
.stabs{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:8px}.stabs button{background:#1B2457;border:3px solid transparent;border-radius:18px;padding:6px 2px;display:flex;flex-direction:column;align-items:center;font:800 15px 'Baloo 2'}.stabs button.on{border-color:#FFC93C;background:#24306B}.stabs span{width:46px;height:46px;display:flex}.stabs span .ship,.stabs span .pilot{width:46px;height:46px}
.adlt{margin-top:auto;flex:none;background:#5B3FC4;border:3px solid #8E74F0;color:#fff;border-radius:20px;padding:12px 16px;min-height:72px;display:flex;align-items:center;gap:14px;text-align:left}.adlt b{display:block;font:800 21px/1.15 'Baloo 2'}.adlt .grow span{font-size:14px;font-weight:700;color:#E6DFFF}
.scr.storm{z-index:0}.scr.storm::before{content:"";position:absolute;inset:0;z-index:-1;pointer-events:none;background:radial-gradient(circle at 50% 45%,transparent 25%,rgba(74,36,67,.75));animation:stormp 2.2s ease-in-out infinite alternate}.scr.storm::after{content:"";position:absolute;inset:0;z-index:-1;pointer-events:none;background:#fff;opacity:0;animation:stormf 5.5s linear infinite}
@keyframes stormp{from{opacity:.55}to{opacity:1}}@keyframes stormf{0%,86%,100%{opacity:0}88%{opacity:.28}90%{opacity:0}92%{opacity:.16}94%{opacity:0}}
.storm .mudin img{animation:wob .5s ease-in-out infinite}
.mx0 .ans.mixd:not(.no){animation:mwob 1.3s ease-in-out infinite alternate}.mx0 .ans.mixd:nth-child(even):not(.no){animation-delay:-.65s}@keyframes mwob{from{rotate:-12deg}to{rotate:12deg}}
.mx1 .ans.mixd:not(.no){animation:mspin 3.4s linear infinite}.mx2 .ans.mixd:not(.no){animation:mspin 1.5s linear infinite}.mx1 .ans.mixd:nth-child(even):not(.no),.mx2 .ans.mixd:nth-child(even):not(.no){animation-direction:reverse}@keyframes mspin{from{rotate:0deg}to{rotate:360deg}}
.ans.mixd:nth-child(4n+1){rotate:-7deg}.ans.mixd:nth-child(4n+2){rotate:6deg}.ans.mixd:nth-child(4n+3){rotate:5deg}.ans.mixd:nth-child(4n){rotate:-8deg}.mixm{position:fixed;z-index:60;pointer-events:none}
.tq #dmw.dmon{background:#1B2457;color:#F5F3FF;border-radius:18px;padding:10px 12px}
.tfield,.kfield,#bfield{position:relative;flex:1;min-height:0;overflow:hidden;margin-top:8px;touch-action:none}
.mrock.fbub.tans{margin-top:-42px;pointer-events:none;font-size:26px;border-color:transparent;background:radial-gradient(circle,rgba(20,40,120,.8) 60%,transparent 70%)}.tfield .mrock.tans .w1,.kfield .mrock .w1{font-size:15px}
.thead{position:absolute;left:0;top:0;width:64px;height:64px;z-index:3;pointer-events:none}.thead .ship{width:64px;height:64px}.tcar{position:absolute;left:0;top:0;width:58px;height:64px;z-index:2;pointer-events:none}.tcar span{position:absolute;left:10px;top:0;width:38px;height:38px}
.tst{position:absolute;left:0;top:0;width:48px;height:48px;pointer-events:none}#tnight{position:absolute;inset:0;z-index:1;pointer-events:none}
.mrock.tans::before,.bubb::before{content:"";position:absolute;inset:-9px;background:url(art/atl_mg_v4.webp) 20% 0/600% 200%;pointer-events:none}.mrock.tans span,.bubb>span{position:relative}.krail{position:absolute;left:0;right:0;top:0;height:16px;background:#9EA3D0;border-bottom:4px solid #0B0F26}#kline{position:absolute;left:0;top:14px;width:4px;background:#C9CBEA}#kclaw{position:absolute;left:0;top:0;z-index:3}
.mrock.cap{bottom:8px;width:84px;height:112px;margin-left:-42px;padding:38px 3px 0;font-size:25px;color:#0B0F26;text-shadow:none;background:none;border:0;box-shadow:none;pointer-events:none}.mrock.cap>span{position:relative}
.egg{position:absolute;left:-33px;top:-9px;width:150px;height:130px;background:url(art/atl_mg_v4.webp) 80% 0/600% 200% no-repeat color-mix(in srgb,var(--cc) 60%,#fff);background-blend-mode:multiply;-webkit-mask:url(art/atl_mg_v4.webp) 80% 0/600% 200% no-repeat;mask:url(art/atl_mg_v4.webp) 80% 0/600% 200% no-repeat}.mrock.cap.no{opacity:0;transform:none}
.kwon{display:flex;justify-content:center;gap:8px;padding:8px 16px 0}.kwon span{width:46px;height:46px;border-radius:50%;background:rgba(11,15,38,.6);border:3px dashed #5561A8}.kwon span.on{border:3px solid #FFC93C}
.bubb{position:absolute;left:0;top:0;width:108px;height:108px;border-radius:50%;border:4px solid transparent;background:radial-gradient(circle,rgba(245,250,255,.95) 40%,rgba(200,230,255,.7) 58%,transparent 66%);color:#0B0F26;font:800 27px 'Baloo 2';padding:0;display:flex;align-items:center;justify-content:center}.bubb.no{border-color:#FF5A6E}.bubb.no span{animation:shake .35s}.bpc{display:flex;flex-wrap:wrap;gap:2px;justify-content:center;max-width:80px}.bdots{display:flex;gap:8px;justify-content:center;margin-top:8px}.bdots i{width:16px;height:16px;border-radius:50%;border:3px solid #CFF4FF}.bdots i.on{background:#39D98A;border-color:#39D98A}
.twind{animation:twind 2.6s ease-in-out infinite;transform-origin:50% 100%}@keyframes twind{0%,100%{transform:rotate(-2.5deg)}50%{transform:rotate(2.5deg)}}
.stk{width:62px;height:62px;border-radius:16px;display:flex;align-items:center;justify-content:center;padding:4px;background:#0E1433;overflow:hidden}.stk>*{filter:brightness(0) opacity(.35)!important}.stk.on{background:#F5F3FF;border:3px solid #fff;box-shadow:0 2px 6px rgba(0,0,0,.45)}.stk.on>*{filter:none!important}.agr{display:grid;grid-template-columns:repeat(4,1fr);gap:8px;justify-items:center;margin-top:10px}
.colgr{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:8px;margin-top:12px}.colgr.mini{grid-template-columns:repeat(8,minmax(0,1fr));gap:4px}.colgr.mini .cslot{border-radius:10px;padding:3px 0}.cslot{position:relative;display:flex;flex-direction:column;align-items:center;gap:2px;min-width:0;padding:5px 2px;border-radius:14px;background:#0E1433;color:#8E97CC;border:2px solid transparent}.cslot span{height:60px;display:flex;align-items:center;justify-content:center}.mini .cslot span{height:36px}.cslot span>*{filter:brightness(0) invert(1) opacity(.2)}.cslot.on{background:#24306B;border-color:#FFC93C;color:#F5F3FF}.cslot.on span>*{filter:none}.cslot small{font-weight:800;font-size:11px;line-height:1.1;text-align:center;overflow-wrap:anywhere;hyphens:auto}.cslot.sel{background:#2A5CC9;border-color:#fff}.cslot.nw::after{content:"";position:absolute;right:-4px;top:-4px;width:16px;height:16px;border-radius:50%;background:#FF5A6E;border:2px solid #fff}
.colnum{font:800 22px 'Baloo 2';color:#FFC93C}.colall{display:flex;align-items:center;gap:8px;font-weight:800;color:#FFC93C;margin-top:10px}.colpg .colgr{margin-bottom:8px}.colnew{display:inline-flex;align-items:center;justify-content:center;min-width:26px;height:26px;margin-left:8px;border-radius:13px;background:#FF5A6E;color:#0B0F26;font:800 16px 'Baloo 2';font-style:normal}
#colx{position:relative;display:flex;flex-direction:column;gap:10px;text-align:center}#sheet .in>#colx{padding-right:0!important}#colx h2{padding:0 50px}#colx .colst{position:relative;height:166px}#colx .rays{left:50%;top:50%}.colbig{position:absolute;left:50%;top:8px;width:150px;margin-left:-75px;z-index:5;display:flex;justify-content:center;animation:stkin .5s}.colcnt{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;gap:12px;font:800 34px 'Baloo 2';color:#F5F3FF;opacity:0}.colcnt b{font-size:96px;line-height:1;color:#FFC93C}.colnm{font:800 26px/1 'Baloo 2'}.colx-rm .colbig{display:none}.done .colcnt{opacity:1;animation:stkin .5s}.colleft{font:800 26px/1.1 'Baloo 2';color:#FFC93C;opacity:0}.done .colleft{opacity:1;animation:sgpop .4s ease-out}.cslot.cin{animation:stkin .5s;box-shadow:0 0 0 4px #fff,0 0 24px 8px #FFC93C}#colx .btn{visibility:hidden}#colx.done .btn{visibility:visible}
.nstk{display:flex;align-items:center;gap:14px;background:#0E1433;border-radius:20px;padding:10px 14px}.nstk .stk{width:76px;height:76px;flex:none;animation:stkin .5s}@keyframes stkin{0%{transform:scale(0) rotate(-40deg)}70%{transform:scale(1.2)}100%{transform:none}}.nstk p{margin:0;color:#fff;font:800 20px/1.15 'Baloo 2'}.nxt{display:block;font-size:14px;font-weight:700}
.nf{position:relative;margin:0 auto;max-width:100%}.nf b{position:absolute;transform:translate(-50%,-50%);font-family:"Baloo 2",sans-serif;font-weight:800;line-height:1}
.coins{display:flex;flex-wrap:wrap;gap:8px;justify-content:center;align-items:center;max-width:306px;margin:0 auto}.coins{--cz:var(--z1,1)}.eq .coins{margin-bottom:8px}.qfig .coins,.bfig .coins{--cz:var(--z2,1);align-content:center}.pkc .coins{--cz:1}.hrow[style*="--cz"] .hzb{padding:4px 5px}.coin svg{position:absolute;inset:0;width:100%;height:100%}.coin b{position:relative}.coin:not(.kg){width:calc(var(--w)*var(--cz,1));height:calc(var(--h)*var(--cz,1));font-size:calc(17px*var(--cz,1))}.coin{position:relative;display:inline-flex;align-items:center;justify-content:center;color:#0B0F26;font:800 17px "Baloo 2",sans-serif;font-style:normal;flex:none}.coin.kg{border-radius:9px;background:#5561A8;color:#fff;height:36px;padding:0 8px;min-width:34px}
.mirg{display:grid;position:relative;margin:0 auto;justify-content:center}.mc{display:block;box-sizing:border-box;height:calc(var(--c) - 3px);width:calc(var(--c) - 3px);border-radius:7px;border:1.5px solid #5561A8;padding:0;margin-bottom:3px}.mirg u{position:absolute;top:-4px;bottom:0;border-left:4px dashed #3DDCFF}
.barg{display:flex;gap:10px;justify-content:center}.barg>div{display:flex;flex-direction:column;align-items:center;gap:5px}.barg .hzb{min-width:56px}.bcol{display:flex;flex-direction:column;gap:2px}.eq .opic{display:inline-block;vertical-align:-7px}.bcol i{width:42px;height:9px;border-radius:3px;border:1px solid #5561A8;box-sizing:border-box}
.ragb{grid-column:1/-1}.rcode{font:700 17px/1.45 ui-monospace,Menlo,Consolas,monospace;text-align:left;background:#0E1433;color:#F5F3FF;border-radius:12px;padding:8px 14px;white-space:pre-wrap}.rlst{display:flex;flex-wrap:wrap;gap:8px;justify-content:center}.rlst b{background:#24306B;color:#F5F3FF;border-radius:10px;padding:4px 11px;font:800 22px 'Baloo 2'}
.hungl{display:flex;align-items:center;gap:12px;padding:10px 16px;font-size:18px}
.pcard{padding:14px 16px;display:flex;flex-direction:column;gap:10px}.prow{display:flex;justify-content:space-between;align-items:baseline;font-weight:800}.prow .disp{font-size:24px}.slots{display:flex;gap:8px}.slots i{opacity:.22;filter:grayscale(1)}.slots i.on{opacity:1;filter:none}.pbtn{display:grid;grid-auto-flow:column;grid-auto-columns:minmax(0,1fr);gap:10px}.pbtn .btn{display:flex;align-items:center;justify-content:center;gap:8px;padding:0 8px}.ckc{background:#0B0F26;color:#FFC93C;border-radius:20px;padding:1px 10px;font-size:16px}
.gtw{animation:twk 1.3s ease-in-out infinite alternate}.gau{animation:gau 2.4s ease-in-out infinite alternate;transform-origin:94px 100px}@keyframes gau{from{opacity:.55;transform:scale(.88)}to{opacity:1;transform:scale(1)}}.ghue{animation:ghue 9s linear infinite}@keyframes ghue{50%{filter:hue-rotate(70deg)}}.gtl{animation:gtl 1.8s ease-in-out infinite alternate;transform-origin:120px 172px}@keyframes gtl{from{transform:rotate(-7deg)}to{transform:rotate(7deg)}}#hroom{isolation:isolate}#hwrap{position:relative;flex:none}.harr{position:absolute;right:10px;top:236px;width:56px;height:56px;border-radius:50%;background:#FFC93C;color:#0B0F26;display:grid;place-items:center;z-index:20;box-shadow:0 4px 0 #B8860B}.harr.l{right:auto;left:10px}.harr.l svg{transform:scaleX(-1)}
.hbg{position:absolute;top:0;height:100%;width:984px;pointer-events:none}.hstar{position:absolute;transform:translate(-50%,-50%);background:none;padding:6px;display:flex;flex-direction:column;align-items:center;font:800 14px 'Baloo 2';color:#FFE58A;text-shadow:0 1px 3px #0B0F26,0 0 6px #0B0F26;z-index:4}.hstar svg{animation:twk 1.8s ease-in-out infinite alternate}
.ptri{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:10px}.ptri button{position:relative;background:#24306B;border:3px solid #3A4A96;border-radius:20px;min-height:92px;padding:8px 4px 6px;display:flex;flex-direction:column;align-items:center;justify-content:flex-end;gap:2px;font:800 18px 'Baloo 2';color:#F5F3FF}.ptri .main{border-color:#FFC93C;background:#3A3A7A}.ptri .slp{opacity:.55}.ptri .ckc{position:absolute;right:4px;top:4px;font-size:14px;padding:0 8px}.ptri .bar{width:84%;height:10px;margin:0 0 4px}
.wgrid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:10px;max-height:300px;overflow-y:auto}.wgrid .it b{font-size:13px;line-height:1.1}.shelf{position:relative;width:100%;height:100%;display:grid;grid-template-columns:repeat(4,1fr);grid-template-rows:repeat(3,1fr);background:#5B3A22;border:5px solid #8A5A33;border-radius:12px;padding:2px}.shelf i{display:grid;place-items:center;border-bottom:4px solid #A9713F;background:rgba(20,10,5,.45)}.shelf i>*{max-width:96%;max-height:96%}
#hdark{position:absolute;inset:0;z-index:30;background:#0B0F26;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:6px;font:800 34px 'Baloo 2';color:#fff}#hdark b{font-size:86px;line-height:1;color:#FFC93C}.hhide{position:absolute;transform:translate(-50%,-100%);background:none;padding:0;z-index:800;filter:drop-shadow(0 6px 5px rgba(0,0,0,.5))}.hpod{position:absolute;width:130px;height:130px;margin:-130px 0 0 -65px;z-index:820;pointer-events:none}
#hglow.disco{background:radial-gradient(circle at 20% 80%,rgba(255,90,170,.55),transparent 34%),radial-gradient(circle at 50% 70%,rgba(61,220,255,.5),transparent 34%),radial-gradient(circle at 80% 85%,rgba(255,201,60,.5),transparent 34%),rgba(20,10,70,.4)!important;animation:dsco 2.4s ease-in-out infinite alternate}@keyframes dsco{from{background-position:-60px 0,0 0,60px 0,0 0}to{background-position:60px 0,0 -40px,-60px 0,0 0}}
.trpb{display:flex;flex-direction:column;align-items:center;font:800 14px 'Baloo 2'}.trpb b{background:#0B0F26;color:#FFC93C;border-radius:12px;padding:0 8px;margin-top:-6px}.pcard .pbtn .btn[data-act=hfood]{gap:4px}.btn[data-act=hfood] .ckc{padding:1px 7px;font-size:15px}.btn[data-act=hfood] svg{width:22px;height:22px}.galsil{display:block}.galsil svg{filter:brightness(0) drop-shadow(0 0 5px #B07CFF)}
.foods{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:8px}.foods button{background:#0E1433;border:3px solid #FFC93C;border-radius:18px;padding:8px 4px;display:flex;flex-direction:column;align-items:center;gap:2px;min-height:100px}.foods b{font:800 13px 'Baloo 2'}.foods span{font-size:13px;font-weight:700;color:#C9CBEA}.foods .none{border-color:#2E3A7A}.foods .none svg{filter:brightness(0) invert(.38)}#sheet .in>#fchest{padding:0!important}.foods button:disabled{cursor:default}.cshow{display:flex;flex-direction:column;align-items:center;gap:14px;text-align:center}.wbox{position:relative;width:390px;height:460px;margin:0 -18px;display:flex;align-items:center;justify-content:center;max-width:none;flex:none}
#sheet .in:has(#fchest){height:100%;max-height:100%;border-radius:0;justify-content:center;background:#0B1038 url(art/bg_wheel.webp) center/cover no-repeat;overflow:hidden}#sheet .in>#fchest{position:relative;z-index:1}#fchest h2{font-size:30px;text-shadow:0 3px 0 #0B0F26}#fchest .btn{width:100%}
.fxw{position:absolute;left:50%;top:50%;background:url(art/atl_fx_wheel.webp) 0 0/400% 100% no-repeat;pointer-events:none;z-index:2}
.rays{position:absolute;left:50%;top:50%;width:420px;height:420px;margin:-210px;border-radius:50%;background:repeating-conic-gradient(var(--c,#FFE58A) 0 9deg,transparent 9deg 24deg);-webkit-mask:radial-gradient(circle,#000 10%,transparent 68%);mask:radial-gradient(circle,#000 10%,transparent 68%);opacity:.5;animation:spin 18s linear infinite;pointer-events:none}
.halo{position:absolute;left:50%;top:50%;width:260px;height:260px;margin:-130px;border-radius:50%;background:radial-gradient(circle,var(--c,#FFE58A),transparent 68%);opacity:.65;pointer-events:none}
.cshow .rays{opacity:0;transition:opacity .4s}.cshow .halo{opacity:.25;transform:scale(.5);transition:all 1.1s ease-in}.cshow.open .rays{opacity:.55}.cshow.open .halo{opacity:.7;transform:scale(1.25);transition-duration:.3s}
.wchest{position:relative;width:250px;height:250px;background:url(art/atl_chest.webp) 0 0/300% 100% no-repeat;transition:transform .7s cubic-bezier(.4,0,.6,1),opacity .5s .3s}.cshow.ajar .wchest{background-position:50% 0}.cshow.open .wchest{background-position:100% 0;transform:translateY(20px) scale(1.12)}.cshow.spin .wchest{transform:translateY(150px) scale(.4);opacity:0}
.wstand{position:absolute;left:25px;bottom:0;width:340px;height:170px;animation:wst2 .6s .25s ease-out both}@keyframes wst2{from{opacity:0;transform:translateY(60px)}to{opacity:1;transform:none}}
.wheel{position:absolute;left:-3px;top:0;width:396px;height:396px;animation:wup .8s cubic-bezier(.25,1.35,.5,1) both}@keyframes wup{from{transform:translateY(60px) scale(.05)}to{transform:none}}.wheel #wrot{width:100%;height:100%;display:block;will-change:transform}.wheel text{font-family:'Baloo 2';font-weight:800;fill:#fff;text-anchor:middle;paint-order:stroke;stroke:#0B0F26;stroke-width:3px;stroke-linejoin:round}
.whub,.wpin{position:absolute;left:50%;background:url(art/atl_wheel_parts.webp) 0 0/200% 100% no-repeat}.whub{top:50%;width:82px;height:82px;margin:-41px}.wpin{background-position:100% 0;top:-20px;width:84px;height:84px;margin-left:-42px;transform-origin:50% 15%;filter:drop-shadow(0 4px 4px rgba(0,0,0,.6));transition:opacity .3s}.wheel.thin .wpin{opacity:.25}
.wheel.won .wsl{opacity:.35;transition:opacity .3s}.wheel.won .wsl.hit{opacity:1;stroke:#fff;stroke-width:3}.wprize{position:relative;width:200px;height:190px;margin:0 auto;display:flex;align-items:center;justify-content:center}.wprize .foodup{position:relative}
@media (prefers-reduced-motion:reduce){.rays,.wstand,.wheel{animation:none}}
.foodup{animation:foodup .7s cubic-bezier(.3,1.5,.6,1) both}@keyframes foodup{from{transform:translateY(80px) scale(.2)}to{transform:none}}
.pcard{padding:10px 14px;gap:8px}.pcard .prow{align-items:center;gap:8px;white-space:nowrap}.pcard .ckc{display:inline-flex;align-items:center;gap:5px}.pmeta{display:flex;align-items:center;gap:12px;min-height:34px}.pmeta .slots{gap:4px;flex:none}.pmeta p{line-height:1.25}.pcard .pbtn{gap:8px}.pcard .pbtn .btn{min-height:46px;font-size:16px;padding:0 4px;white-space:nowrap}
.hwho .hbub{position:absolute;left:50%;top:-40px;margin-left:-21px;width:42px;height:42px;border-radius:50%;background:#F5F3FF;display:flex;align-items:center;justify-content:center;box-shadow:0 3px 0 rgba(0,0,0,.35)}
.pkbig{display:flex;align-items:center;gap:14px;width:100%;border:0;border-radius:20px;padding:18px 16px;color:#14182f;text-align:left;cursor:pointer;flex:none}.pkbig span{flex:1;display:flex;flex-direction:column;gap:3px}.pkbig b{font:800 20px/1.15 'Baloo 2'}.pkbig small{font-size:15px;line-height:1.35;font-weight:600;color:#363b66}
.pkrow{min-height:52px;width:100%;padding:8px 14px;border:3px solid #E3E4F7;border-radius:16px;background:#fff;color:#14182f;text-align:left;display:flex;flex-direction:column;justify-content:center;cursor:pointer}.pkrow[aria-pressed=true]{border-color:#4A56C9;background:#E8EAFF}.pkrow small{font-size:14px;line-height:1.3;color:#4a5080}.pk3{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:8px}.pk3 .pkrow{align-items:center;padding:8px 4px}
.pkst{margin:0;padding:0;list-style:none;counter-reset:k;display:flex;flex-direction:column;gap:10px}.pkst li{counter-increment:k;display:flex;gap:10px}.pkst li::before{content:counter(k);flex:none;width:28px;height:28px;border-radius:50%;background:#FFE9A8;display:grid;place-items:center;font:800 16px/1 'Baloo 2'}
.pkbars{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:10px;align-items:end;text-align:center}.pkbars>div{display:flex;flex-direction:column;align-items:center;gap:4px}.pkbars i{display:block;width:44px;max-width:100%;background:#4A56C9;border-radius:6px 6px 0 0}.pkbars span{font-size:13px;line-height:1.2;color:#4a5080;min-height:32px}
.pkv{display:flex;flex-direction:column;gap:14px}.pkw{position:relative;width:354px;height:501px;overflow:hidden;border-radius:6px;background:#fff;box-shadow:0 2px 8px rgba(20,24,47,.25);flex:none}.pkw .pkdoc{transform:scale(.44585);transform-origin:0 0}
.pkdoc{width:794px;color:#14182f;font:500 17px/1.4 Nunito,sans-serif;text-align:left}.pkp{width:794px;min-height:1123px;box-sizing:border-box;background:#fff;padding:40px 56px 28px;display:flex;flex-direction:column;gap:18px}
.pkdoc h1{font:800 36px/1.1 'Baloo 2',sans-serif;margin:0}.pkdoc h2{font:800 22px/1.2 'Baloo 2',sans-serif;margin:0}.pkdoc p{margin:0}.pkh{display:flex;gap:20px;align-items:center}.pkh>div{flex:1}.pkh img{object-fit:contain}.pkn{display:flex;gap:24px;margin-top:20px;font-weight:700}.pkn span{flex:1;border-bottom:2px solid #14182f;padding-bottom:3px}.pkn span+span{flex:0 0 150px}
.pkg3{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:16px 26px}.pks{display:flex;align-items:center;gap:8px;font-size:25px;font-weight:700;white-space:nowrap}.pks>b,.pkq>b{font:800 15px/1 'Baloo 2',sans-serif;color:#4a5080;width:20px;flex:none}.pkb{display:inline-grid;place-items:center;height:44px;border:2px solid #14182f;border-radius:10px;color:#B3263A;font:800 24px/1 'Baloo 2',sans-serif;vertical-align:middle;flex:none}
.pkg2{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:14px 26px}.pkc{border:2px solid #D6D8EF;border-radius:16px;padding:10px 14px;display:flex;flex-direction:column;gap:7px}.pkq{display:flex;gap:4px;align-items:baseline}.pkq>div{flex:1;display:flex;flex-direction:column;gap:4px}.pke{font:800 24px/1.3 'Baloo 2',sans-serif}.pke.s{font-size:20px}.pke svg{display:inline-block;vertical-align:-7px}.pka{display:flex;align-items:center;gap:10px;font-weight:700;margin-top:auto!important}
.pko{display:flex;flex-wrap:wrap;gap:6px 8px;margin-top:auto}.pko>span{display:inline-flex;align-items:center;justify-content:center;min-width:44px;padding:5px 9px;border:3px solid transparent;border-radius:999px;font-weight:700}.pko>span.r{border-color:#B3263A}.pko .vh{display:none}
.pkr{flex:1;min-height:70px;border:2px dashed #767C9E;border-radius:16px;padding:10px 16px;font-size:15px;color:#4a5080}.pkf{font-size:14px;text-align:center;color:#4a5080}.pkcol{display:flex;flex-direction:column;gap:10px}.pkdoc ul,.pkdoc ol{margin:0;padding-left:22px}.pkl{flex:1;min-height:150px;background:repeating-linear-gradient(#fff 0 32px,#767C9E 32px 34px)}
.pkg3.w{grid-template-columns:repeat(2,minmax(0,1fr))}.pkc>.clk,.pkc>.clk2{align-self:center}.pkc .srow,.pkc .ntr{color:#F5F3FF}
''';

/// The page that the screens are put in.
const simBody = r'''
<div id="stage">
  <div id="phone">
    <svg id="sky" aria-hidden="true" width="390" height="844"></svg>
    <div id="view"></div>
    <div id="travel" aria-live="polite"><div id="tstage" style="position:absolute;inset:0"></div><p class="disp" style="font-size:24px;position:absolute;left:0;right:0;bottom:120px;text-align:center" id="travelText"></p></div>
    <div id="sheet" role="dialog" aria-modal="true"><div class="in" id="sheetIn"></div></div>
  </div>
</div>''';
