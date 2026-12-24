const $=s=>document.querySelector(s)
const ua=navigator.userAgent
const mac=/Macintosh/.test(ua)&&navigator.maxTouchPoints<2
const cta=$('#primary')
if(cta){
 const platform=/Android/.test(ua)?'Android':/Windows/.test(ua)?'Windows':mac&&document.querySelector('meta[name=mac-build]')?'Mac':null
 if(platform){
  cta.href='downloads/Velocity_v0.7.5_'+{Windows:'Windows_x64.zip',Android:'Android.apk',Mac:'macOS.zip'}[platform]
  cta.download=''
  $('#primary span').textContent='Download for '+platform
  $('#primary use').setAttribute('href','#'+(platform==='Mac'?'apple':platform.toLowerCase()))
 }else{
  if(mac){cta.href='downloads.html#macOptions';$('#primary span').textContent='Mac downloads'}
  $('.other').href='features.html'
  $('.other').textContent='See features'
 }
}
if($('#donate')){
 const config=window.velocityConfig||{}
 const host=location.hostname.match(/^([\w-]+)\.github\.io$/i)
 const project=location.pathname.split('/').filter(Boolean)[0]
 const repo=host?host[1]+'/'+(project&&!project.includes('.')?project:location.hostname):config.repository
 $('#donate').href='https://github.com/'+repo+'/issues/new?title=How%20can%20I%20support%20Velocity%3F'
 if(/^https:\/\/[^\s]+$/i.test(config.donationURL)){
  const url=new URL(config.donationURL)
  $('#donate').href=url.href
  $('#donate').textContent='Donate to Velocity ↗'
  $('#donationNote').textContent='Your contribution is optional. Payments are handled by '+url.hostname+'.'
 }
}
let scene=0
const names=['Blue hour','Afterglow','Aurora']
document.querySelectorAll('.switch button').forEach((btn,i)=>btn.onclick=()=>{
 scene=(scene+(i?1:2))%3
 document.querySelectorAll('.sky img').forEach((img,n)=>img.style.opacity=n===scene?1:0)
 $('.switch small').textContent='Wallpaper 0'+(scene+1)+' / 03'
 $('.switch strong').textContent=names[scene]
 document.documentElement.style.setProperty('--a',['#7be7ff','#ffc3b1','#85f6d6'][scene])
})
const buttons=document.querySelectorAll('[data-view]')
buttons.forEach(btn=>btn.onclick=()=>{
 buttons.forEach(other=>other.setAttribute('aria-pressed',String(other===btn)))
 const img=$('.screen img')
 img.src='assets/'+btn.dataset.view+'.webp'
 img.alt='Velocity on Windows — '+btn.textContent.slice(2).trim()
})

// A manually uploaded app can also be served without the Pages workflow.
if($('#pending') && /^https?:$/.test(location.protocol)){
 const file='downloads/Velocity_v0.7.5_macOS.zip'
 fetch(file,{method:'HEAD',cache:'no-store'}).then(r=>{
  if(r.status!==200||r.redirected||!/(zip|octet-stream)/i.test(r.headers.get('content-type')||''))return
  const a=document.createElement('a')
  a.id='macApp';a.href=file;a.download='';a.textContent='Download app ZIP ↓'
  $('#pending').replaceWith(a)
 }).catch(()=>{})
}
