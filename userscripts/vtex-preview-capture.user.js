// ==UserScript==
// @name         VTEX CMS Preview Capture
// @namespace    raul.faststore.tools
// @version      1.0.0
// @description  Captura URLs de /api/preview del CMS VTEX y las copia al portapapeles
// @match        https://*.myvtex.com/admin/*
// @match        https://*.vtex.com/admin/*
// @grant        none
// ==/UserScript==

(function () {
    'use strict'

    if (window.__vtexPreviewCaptureInstalled) return
    window.__vtexPreviewCaptureInstalled = true

    const originalOpen = window.open

    function handlePreviewUrl(url) {
        if (typeof url !== 'string') return
        if (!url.includes('/api/preview')) return

        console.log('[vtex-preview] intercepted:', url)

        navigator.clipboard.writeText(url).then(
            () => console.log('[vtex-preview] copied to clipboard'),
            (err) => console.log('[vtex-preview] clipboard failed:', err)
        )
    }

    window.open = function (...args) {
        const url = args[0]
        handlePreviewUrl(url)
        return originalOpen.apply(this, args)
    }

    console.log('[vtex-preview] userscript installed')
})()