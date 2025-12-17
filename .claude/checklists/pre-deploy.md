# Pre-Deploy Checklist

Complete this checklist before deploying to production.

## Code & Tests

- [ ] **All tests pass**: Full test suite is green
- [ ] **E2E tests pass**: End-to-end tests succeed
- [ ] **Build succeeds**: Production build completes successfully
- [ ] **No console errors**: Browser console is clean
- [ ] **Type check passes**: No TypeScript errors
- [ ] **Linting passes**: No ESLint warnings or errors

## Code Review

- [ ] **PR approved**: Pull request has required approvals
- [ ] **CI/CD green**: All CI checks are passing
- [ ] **No merge conflicts**: Branch cleanly merges with main
- [ ] **Code review comments addressed**: All feedback resolved
- [ ] **QA sign-off**: QA team has approved (if applicable)

## Environment Configuration

- [ ] **Env vars set**: All required environment variables configured in production
- [ ] **Secrets rotated**: Production secrets are different from staging
- [ ] **Database URL**: Correct production database URL
- [ ] **API endpoints**: API URLs point to production
- [ ] **Third-party keys**: Stripe, SendGrid, etc. use production keys

## Database

- [ ] **Migrations ready**: All pending migrations identified
- [ ] **Migration tested**: Migrations tested on staging/production clone
- [ ] **Rollback plan**: Know how to rollback migrations if needed
- [ ] **Backup created**: Recent database backup exists
- [ ] **No destructive changes**: No data-losing migrations (drop table, delete column)

## Security

- [ ] **Dependencies updated**: Critical security updates applied
- [ ] **npm audit clean**: No high/critical vulnerabilities
- [ ] **HTTPS enabled**: Site uses HTTPS
- [ ] **Security headers**: CSP, HSTS, X-Frame-Options configured
- [ ] **Auth tested**: Login/logout/signup work correctly
- [ ] **Rate limiting**: API rate limiting is enabled
- [ ] **CORS configured**: CORS allows only authorized origins

## Performance

- [ ] **Lighthouse score >90**: Performance, Accessibility, Best Practices, SEO
- [ ] **Core Web Vitals**: LCP <2.5s, FID <100ms, CLS <0.1
- [ ] **Bundle size**: JavaScript bundle is optimized
- [ ] **Images optimized**: Images are compressed and use modern formats
- [ ] **Caching configured**: CDN and browser caching setup
- [ ] **Database indexed**: Slow queries have proper indexes

## SEO

- [ ] **Meta tags**: Title, description, OG tags are set
- [ ] **Sitemap**: sitemap.xml exists and is up to date
- [ ] **robots.txt**: robots.txt is configured correctly
- [ ] **Canonical URLs**: Canonical tags prevent duplicate content
- [ ] **404 page**: Custom 404 page exists and is helpful

## Monitoring & Error Tracking

- [ ] **Error tracking**: Sentry/LogRocket/etc. is configured
- [ ] **Analytics**: Google Analytics / PostHog is setup
- [ ] **Logging**: Application logs are being collected
- [ ] **Uptime monitoring**: Uptime robot / Pingdom configured
- [ ] **Alerts configured**: Get notified of errors and downtime

## Feature Flags

- [ ] **Feature flags ready**: New features behind flags if needed
- [ ] **Gradual rollout plan**: Plan for 10% → 50% → 100% rollout
- [ ] **Killswitch ready**: Can quickly disable feature if issues arise

## Documentation

- [ ] **CHANGELOG updated**: Release notes written
- [ ] **Deployment plan**: Step-by-step deployment instructions
- [ ] **Rollback plan**: Know how to rollback if deployment fails
- [ ] **Team notified**: Team knows about upcoming deployment
- [ ] **Users notified**: Users informed of new features / breaking changes (if applicable)

## Communication

- [ ] **Deployment window**: Scheduled during low-traffic time
- [ ] **Team available**: Key team members available during deployment
- [ ] **Support prepared**: Support team knows what's being deployed
- [ ] **Status page**: Status page ready to update if issues occur

## API & Integrations

- [ ] **API versioning**: Breaking API changes are versioned
- [ ] **Third-party services**: Stripe, SendGrid, etc. are in production mode
- [ ] **Webhooks configured**: Webhook URLs point to production
- [ ] **Rate limits**: API rate limits are appropriate for production load

## Mobile (if applicable)

- [ ] **App store ready**: App approved and ready to publish
- [ ] **Push notifications**: Production push certificate configured
- [ ] **Deep links**: Deep links route to production URLs
- [ ] **Analytics**: Mobile analytics (Firebase, Mixpanel) configured

## Final Smoke Tests

- [ ] **Sign up flow**: Can create a new account
- [ ] **Login flow**: Can log in with existing account
- [ ] **Core feature**: Main feature works end-to-end
- [ ] **Payment flow**: Can complete a test transaction (if applicable)
- [ ] **Email delivery**: Transactional emails are delivered

## Pre-Deploy Commands

```bash
# 1. Pull latest
git checkout main
git pull origin main

# 2. Run full test suite
npm test

# 3. Build for production
npm run build

# 4. Check bundle size
npm run analyze  # if configured

# 5. Run Lighthouse
npm run lighthouse  # if configured

# 6. Database migrations (staging first!)
# In staging
npm run db:migrate

# If successful, proceed to production
# In production
npm run db:migrate
```

## Deployment Strategies

### Blue-Green Deployment
- [ ] Green environment ready with new code
- [ ] Switch traffic from blue to green
- [ ] Monitor for errors
- [ ] If issues, switch back to blue

### Canary Deployment
- [ ] Deploy to 10% of users
- [ ] Monitor error rates and metrics
- [ ] If stable, increase to 50%
- [ ] If still stable, deploy to 100%

### Rolling Deployment
- [ ] Deploy to one server at a time
- [ ] Wait for health check
- [ ] Proceed to next server

---

**Critical**: Have a rollback plan ready BEFORE you deploy!
