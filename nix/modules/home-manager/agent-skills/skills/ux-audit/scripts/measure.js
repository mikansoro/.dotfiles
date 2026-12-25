// Deterministic layout measurements for ux-audit. Run with:
//   agent-browser --session <s> eval --stdin < measure.js
//
// Returns one JSON string. Evaluators treat these numbers as ground truth; they cap scores that a
// screenshot alone might overrate. Thresholds follow WCAG 2.2 SC 2.5.8 (24 CSS px minimum),
// SC 2.5.5 and Apple HIG (44 px comfortable), and iOS Safari's focus-zoom rule for inputs
// rendered below 16 px.
(() => {
  const doc = document.documentElement;
  const coarse = matchMedia('(pointer: coarse)').matches;
  const vh = window.innerHeight;

  // Phones widen the layout viewport to fit content that is too wide, so innerWidth hides the
  // overflow. Measure against the device width on touch profiles.
  const vw = coarse ? Math.min(window.innerWidth, screen.width) : window.innerWidth;

  const visible = (el) => {
    const style = getComputedStyle(el);
    if (style.display === 'none' || style.visibility === 'hidden' || Number(style.opacity) === 0) {
      return false;
    }

    const rect = el.getBoundingClientRect();
    return rect.width > 0 && rect.height > 0;
  };

  const label = (el) => {
    const text =
      el.getAttribute('aria-label') ||
      (el.labels && el.labels.length > 0 ? el.labels[0].innerText : '') ||
      el.getAttribute('title') ||
      el.getAttribute('placeholder') ||
      (el.innerText || el.value || '').trim();

    return text.replace(/\s+/g, ' ').slice(0, 60);
  };

  const selector = (el) => {
    if (el.id) {
      return `#${CSS.escape(el.id)}`;
    }

    const parts = [];
    let node = el;

    while (node && node.nodeType === 1 && parts.length < 4) {
      let part = node.tagName.toLowerCase();
      const parent = node.parentElement;

      if (parent) {
        const siblings = Array.from(parent.children).filter((c) => c.tagName === node.tagName);

        if (siblings.length > 1) {
          part += `:nth-of-type(${siblings.indexOf(node) + 1})`;
        }
      }

      parts.unshift(part);
      node = parent;
    }

    return parts.join(' > ');
  };

  const round = (n) => Math.round(n * 10) / 10;

  // Vertical thirds of the first viewport. On phones the bottom third is the easy thumb zone and
  // the top third is the hard one.
  const zone = (rect) => {
    const mid = rect.top + rect.height / 2;

    if (mid < 0 || mid > vh) {
      return 'offscreen';
    }

    if (mid < vh / 3) {
      return 'top';
    }

    return mid < (2 * vh) / 3 ? 'middle' : 'bottom';
  };

  const interactiveQuery = [
    'a[href]',
    'button',
    'input:not([type=hidden])',
    'select',
    'textarea',
    'summary',
    '[role=button]',
    '[role=link]',
    '[role=tab]',
    '[role=menuitem]',
    '[role=checkbox]',
    '[role=switch]',
    '[tabindex]:not([tabindex="-1"])',
  ].join(',');

  const targets = Array.from(document.querySelectorAll(interactiveQuery))
    .filter(visible)
    .map((el) => {
      const rect = el.getBoundingClientRect();
      const style = getComputedStyle(el);

      // Text links inside a sentence are exempt from SC 2.5.8.
      const inline =
        el.tagName === 'A' &&
        style.display === 'inline' &&
        el.parentElement &&
        (el.parentElement.innerText || '').trim().length > (el.innerText || '').trim().length + 20;

      return {
        el,
        tag: el.tagName.toLowerCase(),
        type: el.getAttribute('type') || undefined,
        label: label(el),
        selector: selector(el),
        x: round(rect.left),
        y: round(rect.top + window.scrollY),
        w: round(rect.width),
        h: round(rect.height),
        cx: rect.left + rect.width / 2,
        cy: rect.top + rect.height / 2,
        zone: zone(rect),
        inline,
      };
    });

  // SC 2.5.8 spacing exception: an undersized target passes when a 24 px circle centered on it
  // does not intersect another target or another undersized target's circle.
  const undersized = targets.filter((t) => !t.inline && (t.w < 24 || t.h < 24));
  const spacingFails = new Set();

  for (const a of undersized) {
    for (const b of targets) {
      if (a === b) {
        continue;
      }

      const bUndersized = !b.inline && (b.w < 24 || b.h < 24);
      const dx = Math.max(Math.abs(a.cx - b.cx) - (bUndersized ? 0 : b.w / 2), 0);
      const dy = Math.max(Math.abs(a.cy - b.cy) - (bUndersized ? 0 : b.h / 2), 0);
      const distance = Math.hypot(dx, dy);

      if (distance < (bUndersized ? 24 : 12)) {
        spacingFails.add(a);
      }
    }
  }

  const publicTarget = (t) => ({
    tag: t.tag,
    type: t.type,
    label: t.label,
    selector: t.selector,
    x: t.x,
    y: t.y,
    w: t.w,
    h: t.h,
    zone: t.zone,
  });

  const below24 = undersized.map((t) => ({ ...publicTarget(t), spacingFail: spacingFails.has(t) }));
  const below44 = targets
    .filter((t) => !t.inline && (t.w < 44 || t.h < 44) && !(t.w < 24 || t.h < 24))
    .map(publicTarget);

  const buttons = targets
    .filter((t) => t.tag === 'button' || t.type === 'submit' || t.el.getAttribute('role') === 'button')
    .map((t) => {
      const style = getComputedStyle(t.el);

      return {
        ...publicTarget(t),
        background: style.backgroundColor,
        color: style.color,
        fontWeight: style.fontWeight,
      };
    });

  const formFields = Array.from(document.querySelectorAll('input:not([type=hidden]), select, textarea'))
    .filter(visible)
    .map((el) => {
      const style = getComputedStyle(el);
      const id = el.id;
      const hasLabel = Boolean(
        (id && document.querySelector(`label[for="${CSS.escape(id)}"]`)) ||
          el.closest('label') ||
          el.getAttribute('aria-label') ||
          el.getAttribute('aria-labelledby'),
      );

      return {
        selector: selector(el),
        label: label(el),
        type: el.type || el.tagName.toLowerCase(),
        inputmode: el.getAttribute('inputmode') || undefined,
        autocomplete: el.getAttribute('autocomplete') || undefined,
        fontSizePx: parseFloat(style.fontSize),
        iosZoomOnFocus: parseFloat(style.fontSize) < 16,
        hasLabel,
        placeholderOnlyLabel: !hasLabel && Boolean(el.getAttribute('placeholder')),
      };
    });

  // Content clipped or scrolled inside its own container does not widen the page.
  const insideScroller = (el) => {
    for (let node = el.parentElement; node && node !== document.body; node = node.parentElement) {
      if (getComputedStyle(node).overflowX !== 'visible') {
        return true;
      }
    }

    return false;
  };

  const overflowing = Array.from(document.body.querySelectorAll('*'))
    .filter((el) => {
      if (!visible(el)) {
        return false;
      }

      const rect = el.getBoundingClientRect();
      return rect.right > vw + 1 || rect.left < -1;
    })
    .filter((el) => !insideScroller(el))
    .slice(0, 15)
    .map((el) => {
      const rect = el.getBoundingClientRect();
      return { selector: selector(el), left: round(rect.left), right: round(rect.right) };
    });

  const fixed = Array.from(document.body.querySelectorAll('*'))
    .filter((el) => {
      const position = getComputedStyle(el).position;
      return (position === 'fixed' || position === 'sticky') && visible(el);
    })
    .map((el) => {
      const rect = el.getBoundingClientRect();
      const clippedHeight = Math.max(0, Math.min(rect.bottom, vh) - Math.max(rect.top, 0));

      return {
        selector: selector(el),
        position: getComputedStyle(el).position,
        top: round(rect.top),
        height: round(rect.height),
        viewportCoveragePct: round(((clippedHeight * Math.min(rect.width, vw)) / (vw * vh)) * 100),
      };
    });

  const textNodes = Array.from(document.querySelectorAll('p, li, td, span, label, a, button, h1, h2, h3, h4, h5, h6'))
    .filter((el) => visible(el) && (el.innerText || '').trim().length > 0);

  const smallText = textNodes
    .filter((el) => parseFloat(getComputedStyle(el).fontSize) < 12)
    .slice(0, 15)
    .map((el) => ({
      selector: selector(el),
      text: label(el),
      fontSizePx: parseFloat(getComputedStyle(el).fontSize),
    }));

  // Characters per line, estimated as width over half the font size. Readable body text sits
  // near 45 to 75 characters.
  const longLines = Array.from(document.querySelectorAll('p'))
    .filter((el) => visible(el) && (el.innerText || '').length > 120)
    .map((el) => {
      const fontSize = parseFloat(getComputedStyle(el).fontSize);
      return {
        selector: selector(el),
        approxCharsPerLine: Math.round(el.getBoundingClientRect().width / (fontSize * 0.5)),
      };
    })
    .filter((p) => p.approxCharsPerLine > 90)
    .slice(0, 10);

  const headings = Array.from(document.querySelectorAll('h1, h2, h3, h4, h5, h6'))
    .filter(visible)
    .map((el) => ({ level: Number(el.tagName[1]), text: label(el) }));

  const skippedLevels = headings
    .filter((h, i) => i > 0 && h.level > headings[i - 1].level + 1)
    .map((h) => h.text);

  const viewportMeta = document.querySelector('meta[name=viewport]');

  return (
    {
      url: location.href,
      title: document.title,
      viewport: {
        width: vw,
        layoutWidth: window.innerWidth,
        height: vh,
        dpr: window.devicePixelRatio,
        coarsePointer: coarse,
        meta: viewportMeta ? viewportMeta.getAttribute('content') : null,
        documentHeight: doc.scrollHeight,
        screensTall: round(doc.scrollHeight / vh),
      },
      horizontalOverflowPx: Math.max(0, doc.scrollWidth - vw, window.innerWidth - vw),
      overflowingElements: overflowing,
      landmarks: {
        header: Boolean(document.querySelector('header, [role=banner]')),
        nav: Boolean(document.querySelector('nav, [role=navigation]')),
        main: Boolean(document.querySelector('main, [role=main]')),
        footer: Boolean(document.querySelector('footer, [role=contentinfo]')),
      },
      headings: {
        count: headings.length,
        h1Count: headings.filter((h) => h.level === 1).length,
        skippedLevels,
        outline: headings.slice(0, 20),
      },
      targets: {
        total: targets.length,
        below24: below24,
        below44Count: below44.length,
        below44: below44.slice(0, 25),
        byZone: ['top', 'middle', 'bottom', 'offscreen'].reduce((acc, z) => {
          acc[z] = targets.filter((t) => t.zone === z).length;
          return acc;
        }, {}),
      },
      buttons: buttons.slice(0, 30),
      formFields,
      fixedElements: fixed,
      smallText,
      longLines,
    }
  );
})();
