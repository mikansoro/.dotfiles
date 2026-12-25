// Chromium device emulation sets the viewport, DPR, and user agent but leaves maxTouchPoints at 0.
// Apps that branch on it would otherwise render their desktop variant inside a phone viewport.
Object.defineProperty(Navigator.prototype, 'maxTouchPoints', { get: () => 5, configurable: true });
