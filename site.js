const $=s=>document.querySelector(s)
const ua=navigator.userAgent
const mac=/Macintosh/.test(ua)&&navigator.maxTouchPoints<2
const target=/Android/.test(ua)?'#androidLink':/Windows/.test(ua)?'#win':mac&&$('#mac').href.endsWith('macOS.zip')?'#mac':null
if(target){
 const cta=$('#primary')
 cta.href=$(target).href
 cta.download=''
 $('#primary span').textContent='Download for '+$(target).closest('article').querySelector('h3').textContent
 $('#primary use').setAttribute('href',$(target).closest('article').querySelector('use').getAttribute('href'))
}else{
 $('.other').href='#tour'
 $('.other').textContent='See features'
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
