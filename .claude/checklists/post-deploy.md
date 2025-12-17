# Post-Deploy Checklist

Complete this checklist immediately after deploying to production.

## Immediate Verification (First 5 minutes)

- [ ] **Site is up**: Production URL loads successfully
- [ ] **No 500 errors**: Homepage and main routes return 200 OK
- [ ] **Health check passes**: `/health` or `/api/health` returns OK
- [ ] **Build version**: Verify correct version is deployed
- [ ] **SSL works**: HTTPS loads without certificate warnings

## Core Functionality (First 15 minutes)

- [ ] **Sign up works**: Can create a new account
- [ ] **Login works**: Can log in with existing account
- [ ] **Logout works**: Can log out successfully
- [ ] **Main feature**: Primary user flow works end-to-end
- [ ] **Database connection**: App connects to production database
- [ ] **API responses**: API endpoints return expected data

## Error Monitoring (First 30 minutes)

- [ ] **No new errors in Sentry**: Check error tracking dashboard
- [ ] **Error rate normal**: Error rate hasn't spiked
- [ ] **No console errors**: Browser console is clean
- [ ] **Server logs clean**: No unexpected errors in server logs
- [ ] **Background jobs running**: Cron jobs / workers are processing

## Performance Monitoring (First hour)

- [ ] **Response times normal**: API latency hasn't increased
- [ ] **Page load times OK**: Frontend loads in <3 seconds
- [ ] **Database queries fast**: No slow query alerts
- [ ] **Memory usage stable**: No memory leaks detected
- [ ] **CPU usage normal**: Server CPU within normal range

## Rollback Procedure

If critical issues detected:

```bash
# 1. Notify team immediately
# 2. Revert to previous version
# 3. Verify rollback successful
# 4. Update status page
# 5. Schedule post-mortem
```

## Success Metrics

Deployment is successful if after 24 hours:
- Error rate < baseline + 5%
- Performance within 10% of baseline
- No critical bugs reported
- User engagement stable or improved

---

**Congratulations on the deployment!**
