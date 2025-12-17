# Pre-Push Checklist

Run this checklist before pushing code to remote repository.

## Tests & Quality

- [ ] **All tests pass**: `npm test` succeeds
- [ ] **Build succeeds**: `npm run build` completes without errors
- [ ] **Type check passes**: `npm run type-check` has no errors
- [ ] **Linting passes**: `npm run lint` has no errors
- [ ] **No failing tests**: All test suites are green

## Code Review (Self)

- [ ] **Review your own diff**: Check what you're about to push
- [ ] **No debugging code**: Remove console.logs, debugger statements
- [ ] **No merge conflicts**: Resolve all conflicts properly
- [ ] **No broken imports**: All import paths are correct
- [ ] **No missing dependencies**: `package.json` includes all new packages

## Branch Management

- [ ] **Correct branch**: Pushing to the right branch (not `main` directly)
- [ ] **Branch up to date**: `git pull origin main` to sync with main
- [ ] **Merge conflicts resolved**: If conflicts exist, they're properly fixed
- [ ] **Clean commit history**: Commits are squashed or cleaned up if needed

## Feature Completeness

- [ ] **Feature works**: Manually tested the feature end-to-end
- [ ] **Error handling**: Edge cases and errors are handled
- [ ] **Loading states**: Loading/pending states are implemented
- [ ] **Empty states**: Empty data states are handled
- [ ] **Mobile responsive**: Tested on mobile viewport (if UI changes)

## Database & Migrations

- [ ] **Migrations created**: Database schema changes have migrations
- [ ] **Migrations tested**: Ran migrations locally successfully
- [ ] **Seed data works**: Seed scripts still work (if applicable)
- [ ] **No breaking changes**: DB changes are backwards compatible

## API Changes

- [ ] **API documented**: New endpoints are documented
- [ ] **Breaking changes noted**: API breaking changes are clearly marked
- [ ] **Postman/Swagger updated**: API documentation is current
- [ ] **Error responses**: Proper HTTP status codes and error messages

## Environment Variables

- [ ] **.env.example updated**: New env vars added to example file
- [ ] **Documentation updated**: README mentions new env vars
- [ ] **All environments work**: Dev, staging configs are correct

## Security Check

- [ ] **No secrets committed**: Double-check for API keys, tokens
- [ ] **Dependencies secure**: `npm audit` has no high/critical issues
- [ ] **Auth still works**: Login/logout flow still functional
- [ ] **CORS configured**: API CORS settings are correct

## Performance

- [ ] **Bundle size OK**: Check if bundle size increased significantly
- [ ] **No performance regressions**: App feels as fast as before
- [ ] **Lighthouse score**: Run Lighthouse if UI changes (target: >90)
- [ ] **Memory leaks**: No obvious memory leaks (check DevTools)

## Documentation

- [ ] **README updated**: If adding features, update README
- [ ] **CHANGELOG updated**: Add entry to CHANGELOG.md
- [ ] **Code comments**: Complex logic is documented
- [ ] **API docs updated**: If API changed, update docs

## CI/CD

- [ ] **CI will pass**: Confident that CI pipeline will succeed
- [ ] **No WIP commits**: No "WIP" or "temp" commits remain
- [ ] **Conventional commits**: Commit messages follow convention

## Quick Pre-Push Script

```bash
#!/bin/bash
# Save as .git/hooks/pre-push

echo "Running pre-push checks..."

# Run tests
npm test || exit 1

# Build
npm run build || exit 1

# Type check
npm run type-check || exit 1

# Lint
npm run lint || exit 1

echo "✅ All checks passed! Pushing..."
```

## Final Checklist Before Push

```bash
# 1. Sync with main
git fetch origin
git rebase origin/main

# 2. Run all checks
npm run lint && npm run type-check && npm test && npm run build

# 3. Review changes
git diff origin/main

# 4. Push
git push origin your-branch-name
```

## Automated Pre-Push Hook

```json
{
  "husky": {
    "hooks": {
      "pre-push": "npm test && npm run build"
    }
  }
}
```

---

**Pro Tip**: If any check fails, fix it before pushing. Your future self (and teammates) will thank you!
