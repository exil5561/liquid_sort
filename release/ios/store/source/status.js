const bar=(dark)=>{
const color=dark?'white':'black'
return ios?`<svg viewBox="0 0 440 60" fill="${color}">
<text x="74" y="36" text-anchor="middle" font-family="Arial" font-size="17.5" font-weight="bold" letter-spacing="-.55">9:41</text>
<rect x="157" y="11" width="126" height="37" rx="18.5" fill="#000"/>
<circle cx="264" cy="29" r="6.6" fill="#0c0c11"/><circle cx="264" cy="29" r="3.2" fill="#141629"/>
<g transform="translate(318 23)"><rect y="8" width="3.7" height="4.5" rx="1"/><rect x="5.1" y="5.5" width="3.7" height="7" rx="1"/><rect x="10.2" y="3" width="3.7" height="9.5" rx="1"/><rect x="15.3" width="3.7" height="12.5" rx="1"/></g>
<path transform="translate(342 22)" d="M0 4Q9 -3.7 18 4L15.8 6.4Q9 1 2.2 6.4ZM3.5 7.8Q9 3.3 14.5 7.8L12.2 10.1Q9 7.7 5.8 10.1ZM7 11.4Q9 9.8 11 11.4L9 13.7Z"/>
<g transform="translate(365 23)"><rect x=".5" y=".5" width="25" height="12" rx="3.6" fill="none" stroke="${color}" stroke-opacity=".45"/><rect x="2" y="2" rx="2" width="22" height="9"/><path d="M27 4.5q3 2 0 4z" opacity=".55"/></g></svg>`
:`<svg viewBox="0 0 440 38" fill="${color}"><text x="32" y="25" font-family="Arial" font-size="15" font-weight="600">10:00</text><circle cx="220" cy="19" r="9.4" fill="#030303"/><circle cx="220" cy="19" r="4.4" fill="#121416"/><circle cx="220" cy="19" r="2.4" fill="#181d2b"/><path d="M353 15q10 -8 20 0l-10 12z M373 26h14v-14z M395 12h3v-2h4v2h3v15h-10z"/></svg>`
}
