// mango-icons.jsx — minimal line icons. 1.6px stroke, 24px box.
// All icons accept { size, color, strokeWidth }.

function Ic({ size = 22, color = 'currentColor', strokeWidth = 1.7, children, fill = 'none' }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill={fill}
      stroke={color} strokeWidth={strokeWidth} strokeLinecap="round" strokeLinejoin="round"
      style={{ flexShrink: 0 }}>
      {children}
    </svg>
  );
}

const Icons = {
  // navigation
  back:   (p) => <Ic {...p}><path d="M15 18l-6-6 6-6"/></Ic>,
  close:  (p) => <Ic {...p}><path d="M6 6l12 12M18 6l-12 12"/></Ic>,
  chev:   (p) => <Ic {...p}><path d="M9 18l6-6-6-6"/></Ic>,
  chevDn: (p) => <Ic {...p}><path d="M6 9l6 6 6-6"/></Ic>,
  chevUp: (p) => <Ic {...p}><path d="M6 15l6-6 6 6"/></Ic>,
  more:   (p) => <Ic {...p}><circle cx="5" cy="12" r="1.4" fill="currentColor"/><circle cx="12" cy="12" r="1.4" fill="currentColor"/><circle cx="19" cy="12" r="1.4" fill="currentColor"/></Ic>,
  search: (p) => <Ic {...p}><circle cx="11" cy="11" r="7"/><path d="M21 21l-4.3-4.3"/></Ic>,
  // products / domains
  car:    (p) => <Ic {...p}><path d="M5 17h14M6 17v-4l2.2-5.4A2 2 0 0110.1 6.3h3.8a2 2 0 011.9 1.3L18 13v4"/><circle cx="8" cy="17" r="1.6"/><circle cx="16" cy="17" r="1.6"/></Ic>,
  home:   (p) => <Ic {...p}><path d="M3.5 11L12 4l8.5 7M5 10v9h14v-9"/></Ic>,
  bike:   (p) => <Ic {...p}><circle cx="6" cy="17" r="3"/><circle cx="18" cy="17" r="3"/><path d="M6 17l4-8h5l3 8M10 9l1.5-3h3"/></Ic>,
  // actions
  phone:  (p) => <Ic {...p}><path d="M5.5 4h3l1.6 4-2.1 1.2a11 11 0 005.8 5.8L15 12.9l4 1.6v3a2 2 0 01-2 2A14 14 0 013.5 6a2 2 0 012-2z"/></Ic>,
  wapp:   (p) => <Ic {...p}><path d="M4 20l1.4-4.1A8 8 0 1112 20a8 8 0 01-4-.9L4 20z"/><path d="M9.2 9.2c.2-.6.8-1 1.5-1 .3 0 .6.2.7.6.1.4.4 1.3.5 1.5.1.2.1.3-.1.5l-.4.5c-.2.2-.2.3-.1.5.6 1.1 1.4 1.8 2.4 2.4.2.1.4.1.5-.1l.5-.5c.2-.2.3-.2.5-.1l1.5.7c.4.1.5.4.5.7-.1 1-1 1.7-1.9 1.7-.3 0-.6 0-.9-.1A7.6 7.6 0 018.6 11c-.1-.3-.1-.6-.1-.9 0-.5.2-.8.5-1-.1.1.1.1.2.1z" fill="currentColor" stroke="none"/></Ic>,
  alert:  (p) => <Ic {...p}><path d="M12 4l9.5 16h-19L12 4z"/><path d="M12 10v4M12 17v.5"/></Ic>,
  sos:    (p) => <Ic {...p}><circle cx="12" cy="12" r="9"/><path d="M12 7v5M12 15v.5"/></Ic>,
  doc:    (p) => <Ic {...p}><path d="M6 3h8l4 4v14H6V3z"/><path d="M14 3v4h4"/></Ic>,
  bell:   (p) => <Ic {...p}><path d="M6 17h12l-1.4-1.7a3 3 0 01-.6-1.8V10a4 4 0 10-8 0v3.5a3 3 0 01-.6 1.8L6 17z"/><path d="M10 20a2 2 0 004 0"/></Ic>,
  cloud:  (p) => <Ic {...p}><path d="M7 18a4 4 0 010-8 5 5 0 019.7-1.2A4 4 0 0117 18H7z"/></Ic>,
  rain:   (p) => <Ic {...p}><path d="M7 14a4 4 0 010-8 5 5 0 019.7-1.2A4 4 0 0117 14H7zM8 17l-1 2M12 17l-1 2M16 17l-1 2"/></Ic>,
  storm:  (p) => <Ic {...p}><path d="M7 14a4 4 0 010-8 5 5 0 019.7-1.2A4 4 0 0117 14H7z"/><path d="M11 16l-1.5 3.5h3L11 22"/></Ic>,
  hail:   (p) => <Ic {...p}><path d="M7 13a4 4 0 010-8 5 5 0 019.7-1.2A4 4 0 0117 13H7z"/><circle cx="9" cy="17.5" r="0.8" fill="currentColor"/><circle cx="13" cy="17.5" r="0.8" fill="currentColor"/><circle cx="11" cy="20.5" r="0.8" fill="currentColor"/></Ic>,
  pin:    (p) => <Ic {...p}><path d="M12 21s7-5.5 7-11a7 7 0 10-14 0c0 5.5 7 11 7 11z"/><circle cx="12" cy="10" r="2.5"/></Ic>,
  user:   (p) => <Ic {...p}><circle cx="12" cy="8" r="3.5"/><path d="M5 20a7 7 0 0114 0"/></Ic>,
  users:  (p) => <Ic {...p}><circle cx="9" cy="8" r="3"/><path d="M3 19a6 6 0 0112 0"/><path d="M16 5a3 3 0 010 6M15 19h6a5 5 0 00-3-4.5"/></Ic>,
  share:  (p) => <Ic {...p}><circle cx="6" cy="12" r="2.5"/><circle cx="18" cy="6" r="2.5"/><circle cx="18" cy="18" r="2.5"/><path d="M8.2 11l7.6-3.5M8.2 13l7.6 3.5"/></Ic>,
  plus:   (p) => <Ic {...p}><path d="M12 5v14M5 12h14"/></Ic>,
  check:  (p) => <Ic {...p}><path d="M5 12.5l4.5 4.5L19 7.5"/></Ic>,
  camera: (p) => <Ic {...p}><rect x="3" y="7" width="18" height="13" rx="2"/><circle cx="12" cy="13.5" r="3.5"/><path d="M9 7l1.5-2h3L15 7"/></Ic>,
  upload: (p) => <Ic {...p}><path d="M12 16V5M7 10l5-5 5 5M5 20h14"/></Ic>,
  edit:   (p) => <Ic {...p}><path d="M14 5l5 5-9 9H5v-5l9-9z"/></Ic>,
  trash:  (p) => <Ic {...p}><path d="M5 7h14M10 4h4M7 7l1 13h8l1-13M10 11v5M14 11v5"/></Ic>,
  shield: (p) => <Ic {...p}><path d="M12 3l8 3v6c0 5-3.6 8.3-8 9-4.4-.7-8-4-8-9V6l8-3z"/></Ic>,
  calendar:(p)=> <Ic {...p}><rect x="3.5" y="5" width="17" height="15" rx="2"/><path d="M3.5 10h17M8 3v4M16 3v4"/></Ic>,
  zap:    (p) => <Ic {...p}><path d="M13 3L4 14h6l-1 7 9-11h-6l1-7z"/></Ic>,
  // mango glyph (the logo's "o-with-shield" — simplified inline)
  mangoFruit: (p) => (
    <Ic {...p} strokeWidth={p?.strokeWidth ?? 1.8}>
      <path d="M9.5 5.2c.3-1 1-2 2-2.2"/>
      <path d="M9 5.3c1.4-1.7 4.4-2 4.7-1 0 .6-2.4 1.5-4.7 1z" fill="currentColor"/>
      <path d="M8.5 7c2-.8 4.5.5 5.8 3.8 1.3 3.3 0 7.5-2.8 9-2.7 1.4-6 .3-7-2.5C3.4 14.6 4 11 5 9c.7-1.2 2-1.7 3.5-2z"/>
    </Ic>
  ),
};

Object.assign(window, { Icons, Ic });
