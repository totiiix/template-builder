# Pre-Commit Checklist

Run this checklist before committing code to ensure quality and consistency.

## Code Quality

- [ ] **No console logs**: Remove all `console.log()` statements (except in error handlers)
- [ ] **No commented code**: Remove or explain commented-out code blocks
- [ ] **No TODO comments**: Convert to GitHub issues or complete them
- [ ] **No hardcoded values**: Extract magic numbers/strings to constants
- [ ] **No unused imports**: Remove all unused import statements
- [ ] **No unused variables**: Remove or prefix with `_` if intentionally unused

## TypeScript / Type Safety

- [ ] **No `any` types**: Replace with proper types or use `unknown`
- [ ] **Type all function parameters**: Explicitly type all parameters
- [ ] **Type all function returns**: Explicitly type return values
- [ ] **No type assertions**: Use type guards instead of `as` casts when possible
- [ ] **Interface over type**: Prefer interfaces for object shapes

## Formatting & Linting

- [ ] **Run Prettier**: `npm run format` or `yarn format`
- [ ] **Run ESLint**: `npm run lint` or `yarn lint`
- [ ] **Fix all lint errors**: No ESLint errors remain
- [ ] **Type check passes**: `npm run type-check` succeeds
- [ ] **Follow naming conventions**: camelCase, PascalCase, UPPERCASE as appropriate

## Testing

- [ ] **Tests exist**: New code has corresponding tests
- [ ] **Tests pass locally**: `npm test` succeeds
- [ ] **Coverage maintained**: Coverage doesn't decrease
- [ ] **Edge cases tested**: Null, undefined, empty arrays, etc.
- [ ] **Error cases tested**: Invalid inputs, API failures, etc.

## Security

- [ ] **No secrets in code**: API keys, passwords moved to environment variables
- [ ] **Input validation**: All user inputs are validated
- [ ] **SQL injection protected**: Use parameterized queries or ORM
- [ ] **XSS protected**: User content is sanitized before rendering
- [ ] **Auth checks**: Protected routes verify authentication/authorization

## Performance

- [ ] **No unnecessary re-renders**: Components use React.memo, useMemo when appropriate
- [ ] **Optimized images**: Use next/image or optimized formats (WebP, AVIF)
- [ ] **Lazy loading**: Heavy components are code-split
- [ ] **No large dependencies**: Check bundle size impact of new packages

## Accessibility

- [ ] **Semantic HTML**: Use proper HTML elements (button, nav, header, etc.)
- [ ] **Alt text**: All images have descriptive alt text
- [ ] **ARIA labels**: Interactive elements have accessible names
- [ ] **Keyboard navigation**: All actions work with keyboard only
- [ ] **Focus visible**: Focus states are clearly visible

## Documentation

- [ ] **JSDoc comments**: Public functions have JSDoc descriptions
- [ ] **Complex logic explained**: Non-obvious code has explanatory comments
- [ ] **README updated**: If adding new features, update README
- [ ] **Type exports**: Public types are properly exported

## Git

- [ ] **Meaningful commit message**: Follow conventional commits format
  - `feat:` for new features
  - `fix:` for bug fixes
  - `refactor:` for refactoring
  - `docs:` for documentation
  - `test:` for tests
  - `chore:` for maintenance
- [ ] **Single responsibility**: Commit does one thing
- [ ] **Small commits**: Commit is focused and reviewable

## Quick Commands

```bash
# Run all checks
npm run lint && npm run type-check && npm test

# Auto-fix formatting
npm run format

# Check coverage
npm run test:coverage
```

## Automated Pre-Commit Hook

Consider using husky + lint-staged:

```json
{
  "husky": {
    "hooks": {
      "pre-commit": "lint-staged"
    }
  },
  "lint-staged": {
    "*.{js,jsx,ts,tsx}": [
      "eslint --fix",
      "prettier --write",
      "git add"
    ]
  }
}
```

---

**Remember**: It's easier to maintain quality from the start than to fix issues later!
