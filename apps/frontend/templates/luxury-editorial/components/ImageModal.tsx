'use client'

import { useEffect, useRef, useState, useSyncExternalStore } from 'react'
import { createPortal } from 'react-dom'
import { chromeText } from '../lib/i18n'
import type { Language } from '../lib/language'

interface ImageModalProps {
  open: boolean
  imageUrl: string | null
  language: Language
  cssVars: Record<string, string>
  direction: 'ltr' | 'rtl'
  onClose: () => void
}

const subscribeNoop = () => () => {}

export function ImageModal({
  open,
  imageUrl,
  language,
  cssVars,
  direction,
  onClose,
}: ImageModalProps) {
  const mounted = useSyncExternalStore(subscribeNoop, () => true, () => false)
  const [visible, setVisible] = useState(false)
  const [state, setState] = useState<'open' | 'closing'>('open')
  const [failedUrl, setFailedUrl] = useState<string | null>(null)
  const failed = Boolean(imageUrl) && failedUrl === imageUrl
  const closeRef = useRef<HTMLButtonElement>(null)
  const previouslyFocused = useRef<HTMLElement | null>(null)
  const scrollYRef = useRef(0)

  useEffect(() => {
    if (!open || !imageUrl) return

    previouslyFocused.current = document.activeElement as HTMLElement | null
    scrollYRef.current = window.scrollY

    const originalOverflow = document.body.style.overflow
    document.body.style.overflow = 'hidden'

    const frame = window.requestAnimationFrame(() => {
      setVisible(true)
      setState('open')
      closeRef.current?.focus()
    })

    const onKeyDown = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        event.preventDefault()
        onClose()
        return
      }
      if (event.key !== 'Tab') return
      const focusable = [closeRef.current].filter(Boolean) as HTMLElement[]
      if (focusable.length === 0) return
      event.preventDefault()
      focusable[0].focus()
    }

    document.addEventListener('keydown', onKeyDown)

    return () => {
      window.cancelAnimationFrame(frame)
      document.removeEventListener('keydown', onKeyDown)
      document.body.style.overflow = originalOverflow
      window.scrollTo(0, scrollYRef.current)
      previouslyFocused.current?.focus()
    }
  }, [open, imageUrl, onClose])

  useEffect(() => {
    if (open || !visible) return
    const frame = window.requestAnimationFrame(() => {
      setState('closing')
    })
    const timeout = window.setTimeout(() => {
      setVisible(false)
    }, 220)
    return () => {
      window.cancelAnimationFrame(frame)
      window.clearTimeout(timeout)
    }
  }, [open, visible])

  if (!mounted || !visible || !imageUrl || failed) {
    return null
  }

  return createPortal(
    <div
      data-menu-template="luxury-editorial"
      dir={direction}
      style={cssVars}
    >
      <div
        className="le-modal-backdrop"
        data-state={state}
        role="dialog"
        aria-modal="true"
        aria-label={chromeText('itemImage', language)}
        onClick={onClose}
      >
        <button
          ref={closeRef}
          type="button"
          className="le-modal-close"
          aria-label={chromeText('close', language)}
          onClick={onClose}
        >
          ×
        </button>
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img
          className="le-modal-image"
          src={imageUrl}
          alt={chromeText('itemImage', language)}
          onClick={(event) => event.stopPropagation()}
          onError={() => {
            setFailedUrl(imageUrl)
            onClose()
          }}
        />
      </div>
    </div>,
    document.body
  )
}
