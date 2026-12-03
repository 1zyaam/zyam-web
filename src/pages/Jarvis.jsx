import { useEffect, useRef } from 'react'

/**
 * JARVIS — Zyam's personal command dashboard, live at /jarvis.
 * The dashboard is a self-contained page (PIN lock, settings, charts, kanban)
 * built from the zyam-s-muse-dash artifact and rebranded JARVIS. It is served
 * as a static file (public/jarvis/index.html, generated at build time by
 * scripts/build-jarvis.mjs) inside a full-viewport frame so the React app's
 * routing, base path and TopBar stay out of its way.
 * First open on this origin: Zyam sets his own 4-6 digit PIN on the lock
 * screen (stored on his device only, same as before).
 */
export default function Jarvis() {
  const frameRef = useRef(null)

  useEffect(() => {
    document.title = 'JARVIS'
    return () => { document.title = 'Zyam Web' }
  }, [])

  return (
    <iframe
      ref={frameRef}
      title="JARVIS — personal dashboard"
      src={`${import.meta.env.BASE_URL}jarvis/index.html`}
      style={{
        display: 'block',
        width: '100%',
        height: '100dvh',
        border: 0,
        background: '#0a0a0b',
      }}
    />
  )
}
