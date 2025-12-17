# Accessibility Guidelines (WCAG 2.1 AA)

Complete guidelines for building accessible web applications that meet WCAG 2.1 Level AA standards.

## Four Principles of Accessibility (POUR)

1. **Perceivable**: Information must be presentable to users in ways they can perceive
2. **Operable**: User interface components must be operable
3. **Understandable**: Information and operation must be understandable
4. **Robust**: Content must be robust enough to work with assistive technologies

## Perceivable

### Text Alternatives (1.1)

- [ ] **Alt text for images**: All `<img>` tags have descriptive `alt` attributes
- [ ] **Decorative images**: Decorative images have `alt=""` (empty string)
- [ ] **Icons with text**: Icons paired with text don't need alt text
- [ ] **Icon-only buttons**: Icon buttons have `aria-label`

```tsx
// ✅ Good: Descriptive alt text
<img src="/avatar.jpg" alt="Profile photo of John Doe" />

// ✅ Good: Decorative image
<img src="/decoration.svg" alt="" role="presentation" />

// ✅ Good: Icon with text
<button>
  <SearchIcon aria-hidden="true" />
  Search
</button>

// ✅ Good: Icon-only button
<button aria-label="Close dialog">
  <CloseIcon />
</button>
```

### Time-based Media (1.2)

- [ ] **Video captions**: All videos have captions
- [ ] **Audio transcripts**: Audio content has text transcripts
- [ ] **Audio descriptions**: Important visual info described in audio

### Adaptable (1.3)

- [ ] **Semantic HTML**: Use correct HTML elements (button, nav, header, etc.)
- [ ] **Heading hierarchy**: Proper h1, h2, h3 structure
- [ ] **Lists**: Use ul/ol for lists, not div with bullets
- [ ] **Tables**: Use table, th, td elements with proper scope
- [ ] **Forms**: Label all form inputs

```tsx
// ✅ Good: Semantic HTML
<nav>
  <ul>
    <li><a href="/">Home</a></li>
    <li><a href="/about">About</a></li>
  </ul>
</nav>

// ❌ Bad: Non-semantic HTML
<div>
  <div onClick={() => navigate('/')}>Home</div>
  <div onClick={() => navigate('/about')}>About</div>
</div>

// ✅ Good: Proper heading hierarchy
<h1>Page Title</h1>
<h2>Section 1</h2>
<h3>Subsection 1.1</h3>
<h2>Section 2</h2>

// ✅ Good: Form labels
<label htmlFor="email">Email</label>
<input id="email" type="email" />
```

### Distinguishable (1.4)

- [ ] **Color contrast**: Text contrast ratio ≥ 4.5:1 (normal text), ≥ 3:1 (large text)
- [ ] **Color not only indicator**: Don't rely solely on color (use icons, text, patterns too)
- [ ] **Resize text**: Text can be resized to 200% without loss of content
- [ ] **Images of text**: Avoid text in images (use real text)
- [ ] **Reflow**: Content reflows at 320px width without horizontal scrolling

```css
/* ✅ Good: High contrast */
.text {
  color: #000000;
  background: #FFFFFF;
  /* Contrast ratio: 21:1 */
}

/* ❌ Bad: Low contrast */
.text {
  color: #999999;
  background: #CCCCCC;
  /* Contrast ratio: 1.6:1 - FAILS */
}

/* ✅ Good: Don't rely on color alone */
.error {
  color: red;
  border-left: 4px solid red; /* Visual indicator */
}
.error::before {
  content: '⚠ '; /* Icon indicator */
}
```

## Operable

### Keyboard Accessible (2.1)

- [ ] **All functionality via keyboard**: No mouse-only actions
- [ ] **No keyboard traps**: User can tab away from all elements
- [ ] **Skip links**: "Skip to main content" link at top of page
- [ ] **Keyboard shortcuts**: Document and allow disabling if conflicts exist

```tsx
// ✅ Good: Keyboard accessible
<button onClick={handleClick} onKeyDown={handleKeyDown}>
  Submit
</button>

// ❌ Bad: Mouse-only
<div onClick={handleClick}>Submit</div>

// ✅ Good: Skip link
<a href="#main-content" className="skip-link">
  Skip to main content
</a>
<main id="main-content">...</main>
```

### Enough Time (2.2)

- [ ] **Adjustable timing**: Users can extend time limits
- [ ] **Pause/stop**: Users can pause auto-updating content
- [ ] **No timing**: Avoid unnecessary time limits

```tsx
// ✅ Good: Session timeout with warning
<Dialog>
  <DialogTitle>Session Expiring</DialogTitle>
  <DialogContent>
    Your session will expire in 60 seconds.
  </DialogContent>
  <DialogActions>
    <Button onClick={extendSession}>Continue Session</Button>
  </DialogActions>
</Dialog>
```

### Seizures and Physical Reactions (2.3)

- [ ] **No flashing**: Nothing flashes more than 3 times per second
- [ ] **Animation control**: Respect `prefers-reduced-motion`

```css
/* ✅ Good: Respect reduced motion preference */
@media (prefers-reduced-motion: reduce) {
  * {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
  }
}
```

### Navigable (2.4)

- [ ] **Page titles**: Every page has unique, descriptive title
- [ ] **Focus order**: Tab order is logical
- [ ] **Link purpose**: Link text describes destination
- [ ] **Multiple navigation**: Multiple ways to find pages
- [ ] **Headings and labels**: Descriptive headings and labels

```tsx
// ✅ Good: Descriptive link
<a href="/contact">Contact us</a>

// ❌ Bad: Generic link
<a href="/contact">Click here</a>

// ✅ Good: Page title
<title>User Profile - John Doe | MyApp</title>
```

### Input Modalities (2.5)

- [ ] **Pointer gestures**: Multipoint/path-based gestures have single-pointer alternative
- [ ] **Pointer cancellation**: Click action happens on up-event (not down)
- [ ] **Label in name**: Visual label matches accessible name
- [ ] **Motion actuation**: Motion-triggered actions have UI alternative

## Understandable

### Readable (3.1)

- [ ] **Language of page**: Set HTML `lang` attribute
- [ ] **Language of parts**: Set `lang` on sections in different language

```html
<!-- ✅ Good: Set language -->
<html lang="en">
  <body>
    <p>Hello world</p>
    <p lang="fr">Bonjour le monde</p>
  </body>
</html>
```

### Predictable (3.2)

- [ ] **On focus**: Focus doesn't trigger unexpected context changes
- [ ] **On input**: Input doesn't trigger unexpected changes
- [ ] **Consistent navigation**: Navigation is same across pages
- [ ] **Consistent identification**: Icons/buttons do same thing everywhere

```tsx
// ❌ Bad: Auto-submit on input
<input onChange={(e) => submitForm(e.target.value)} />

// ✅ Good: Explicit submit button
<form onSubmit={handleSubmit}>
  <input onChange={handleChange} />
  <button type="submit">Submit</button>
</form>
```

### Input Assistance (3.3)

- [ ] **Error identification**: Errors are clearly identified
- [ ] **Labels or instructions**: Form inputs have labels
- [ ] **Error suggestion**: Suggest how to fix errors
- [ ] **Error prevention**: Confirm before submitting critical data

```tsx
// ✅ Good: Error handling
<div>
  <label htmlFor="email">Email</label>
  <input
    id="email"
    type="email"
    aria-invalid={errors.email ? 'true' : 'false'}
    aria-describedby={errors.email ? 'email-error' : undefined}
  />
  {errors.email && (
    <span id="email-error" role="alert">
      {errors.email.message}
    </span>
  )}
</div>
```

## Robust

### Compatible (4.1)

- [ ] **Valid HTML**: Use valid HTML (no duplicate IDs, proper nesting)
- [ ] **Name, Role, Value**: All UI components have proper ARIA attributes
- [ ] **Status messages**: Use `role="status"` or `role="alert"` for notifications

```tsx
// ✅ Good: Status message
<div role="status" aria-live="polite">
  Your changes have been saved.
</div>

// ✅ Good: Error alert
<div role="alert" aria-live="assertive">
  Error: Failed to save changes.
</div>
```

## ARIA Best Practices

### When to Use ARIA

- [ ] **First rule of ARIA**: Don't use ARIA if native HTML works
- [ ] **Use semantic HTML first**: button, nav, main, etc.
- [ ] **ARIA for custom widgets**: Use ARIA for custom components

```tsx
// ✅ Good: Native HTML (preferred)
<button>Click me</button>

// ❌ Bad: Unnecessary ARIA
<div role="button" tabIndex={0}>Click me</div>

// ✅ Good: ARIA for custom widget
<div
  role="tab"
  aria-selected={isSelected}
  aria-controls="panel-1"
  tabIndex={isSelected ? 0 : -1}
>
  Tab 1
</div>
```

### Common ARIA Attributes

```tsx
// Labels
aria-label="Close" // Defines accessible name
aria-labelledby="heading-id" // References element with name

// Descriptions
aria-describedby="desc-id" // References element with description

// States
aria-expanded={isOpen} // Collapsible element state
aria-selected={isSelected} // Selection state
aria-checked={isChecked} // Checkbox/radio state
aria-pressed={isPressed} // Toggle button state
aria-disabled={isDisabled} // Disabled state

// Properties
aria-required={true} // Required field
aria-invalid={hasError} // Invalid input
aria-hidden={true} // Hide from screen readers

// Live regions
aria-live="polite" // Announce when idle
aria-live="assertive" // Announce immediately
aria-atomic={true} // Announce entire region
```

## Testing Tools

### Automated Testing

```bash
# Install axe-core for automated a11y testing
npm install --save-dev @axe-core/react

# Use in tests
import { axe } from 'jest-axe'

test('Button should not have accessibility violations', async () => {
  const { container } = render(<Button>Click me</Button>)
  const results = await axe(container)
  expect(results).toHaveNoViolations()
})
```

### Manual Testing

- [ ] **Keyboard only**: Navigate entire site using only keyboard
- [ ] **Screen reader**: Test with NVDA (Windows) or VoiceOver (Mac)
- [ ] **Zoom to 200%**: Ensure everything still works
- [ ] **Color contrast**: Use contrast checker tools
- [ ] **Lighthouse audit**: Run Lighthouse accessibility audit

### Browser Extensions

- **axe DevTools**: Automated accessibility testing
- **WAVE**: Web accessibility evaluation
- **Lighthouse**: Built-in Chrome DevTools
- **Color Contrast Analyzer**: Check color ratios

## Quick Reference Checklist

### Every Page
- [ ] Unique, descriptive title
- [ ] `<html lang="...">` set
- [ ] Landmark regions (header, nav, main, footer)
- [ ] Heading hierarchy (h1, h2, h3...)

### Interactive Elements
- [ ] Keyboard accessible
- [ ] Visible focus indicator
- [ ] ARIA label if no visible text
- [ ] Disabled state clearly indicated

### Forms
- [ ] Labels for all inputs
- [ ] Required fields marked
- [ ] Error messages clear and specific
- [ ] Submit confirmation for critical actions

### Images & Media
- [ ] Alt text for all images
- [ ] Captions for videos
- [ ] Transcripts for audio

### Color & Contrast
- [ ] Text contrast ≥ 4.5:1
- [ ] Large text contrast ≥ 3:1
- [ ] Don't rely on color alone

---

**Goal**: Make your app usable by everyone, regardless of ability!
