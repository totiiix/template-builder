# Security Checklist

Comprehensive security checklist based on OWASP Top 10 and industry best practices.

## OWASP Top 10 (2021)

### 1. Broken Access Control

- [ ] **Authentication required**: Protected routes verify user is logged in
- [ ] **Authorization checks**: Users can only access their own data
- [ ] **Role-based access**: Admin features restricted to admin users
- [ ] **API authorization**: All API endpoints verify permissions
- [ ] **Direct object references**: Use indirect references or ACL checks

```typescript
// ✅ Good: Check authorization
async function getUserProfile(userId: string, requesterId: string) {
  if (userId !== requesterId) {
    throw new ForbiddenError()
  }
  return db.user.findUnique({ where: { id: userId } })
}

// ❌ Bad: No authorization check
async function getUserProfile(userId: string) {
  return db.user.findUnique({ where: { id: userId } })
}
```

### 2. Cryptographic Failures

- [ ] **HTTPS only**: All traffic uses TLS/SSL
- [ ] **Strong passwords**: Min 8 chars, bcrypt with salt
- [ ] **Secure password storage**: Never store plain text passwords
- [ ] **Token security**: JWT secrets are strong and rotated
- [ ] **Data encryption**: Sensitive data encrypted at rest

```typescript
// ✅ Good: Hash passwords
import bcrypt from 'bcrypt'

const hashedPassword = await bcrypt.hash(password, 10)

// ❌ Bad: Plain text passwords
const password = 'user-password' // NEVER DO THIS
```

### 3. Injection

- [ ] **SQL injection prevention**: Use parameterized queries or ORM
- [ ] **NoSQL injection prevention**: Validate and sanitize input
- [ ] **Command injection prevention**: Don't execute user input
- [ ] **XSS prevention**: Sanitize user content before rendering
- [ ] **LDAP/XML injection**: Validate input for special queries

```typescript
// ✅ Good: Parameterized query
const user = await prisma.user.findUnique({
  where: { email: userEmail }
})

// ❌ Bad: String concatenation
const user = await db.query(`SELECT * FROM users WHERE email = '${userEmail}'`)
```

### 4. Insecure Design

- [ ] **Threat modeling**: Identify security risks early
- [ ] **Secure defaults**: Security on by default
- [ ] **Defense in depth**: Multiple layers of security
- [ ] **Fail securely**: Errors don't expose sensitive info
- [ ] **Least privilege**: Grant minimum necessary permissions

### 5. Security Misconfiguration

- [ ] **Error messages**: Don't expose stack traces in production
- [ ] **Default passwords**: Change all default credentials
- [ ] **Unnecessary features**: Disable unused features/ports
- [ ] **Security headers**: Set CSP, HSTS, X-Frame-Options, etc.
- [ ] **Updated dependencies**: Keep dependencies up to date

```typescript
// next.config.js
async headers() {
  return [
    {
      source: '/(.*)',
      headers: [
        {
          key: 'X-Frame-Options',
          value: 'DENY',
        },
        {
          key: 'X-Content-Type-Options',
          value: 'nosniff',
        },
        {
          key: 'Strict-Transport-Security',
          value: 'max-age=31536000; includeSubDomains',
        },
        {
          key: 'Content-Security-Policy',
          value: "default-src 'self'; script-src 'self' 'unsafe-inline' 'unsafe-eval'; style-src 'self' 'unsafe-inline';",
        },
      ],
    },
  ]
}
```

### 6. Vulnerable and Outdated Components

- [ ] **Dependency audits**: Run `npm audit` regularly
- [ ] **Update dependencies**: Keep packages up to date
- [ ] **Remove unused deps**: Delete unnecessary packages
- [ ] **Security advisories**: Subscribe to security alerts
- [ ] **Source verification**: Only install from trusted sources

```bash
# Check for vulnerabilities
npm audit

# Fix vulnerabilities automatically
npm audit fix

# Update dependencies
npm update

# Check outdated packages
npm outdated
```

### 7. Identification and Authentication Failures

- [ ] **Strong passwords**: Enforce password complexity
- [ ] **MFA available**: Offer two-factor authentication
- [ ] **Session management**: Secure session handling
- [ ] **Account lockout**: Prevent brute force attacks
- [ ] **Credential recovery**: Secure password reset flow

```typescript
// Password validation
const passwordSchema = z.string()
  .min(8, 'Password must be at least 8 characters')
  .regex(/[A-Z]/, 'Password must contain uppercase letter')
  .regex(/[a-z]/, 'Password must contain lowercase letter')
  .regex(/[0-9]/, 'Password must contain number')
  .regex(/[^A-Za-z0-9]/, 'Password must contain special character')
```

### 8. Software and Data Integrity Failures

- [ ] **Code signing**: Sign releases and commits
- [ ] **Dependency integrity**: Use lock files (package-lock.json)
- [ ] **CI/CD security**: Secure build pipeline
- [ ] **Update verification**: Verify update authenticity
- [ ] **Serialization security**: Don't deserialize untrusted data

### 9. Security Logging and Monitoring Failures

- [ ] **Log security events**: Authentication, authorization failures
- [ ] **Monitor logs**: Set up alerts for suspicious activity
- [ ] **Tamper protection**: Logs can't be modified by attackers
- [ ] **Log sensitive data**: Don't log passwords, tokens, etc.
- [ ] **Incident response**: Have a plan for security incidents

```typescript
// ✅ Good: Log security events
logger.info('User login attempt', { email, ip, userAgent })

// ❌ Bad: Log sensitive data
logger.info('User login', { email, password }) // NEVER LOG PASSWORDS
```

### 10. Server-Side Request Forgery (SSRF)

- [ ] **Validate URLs**: Check URL scheme and destination
- [ ] **Whitelist domains**: Only allow requests to trusted domains
- [ ] **Disable redirects**: Don't follow redirects blindly
- [ ] **Network segmentation**: Restrict internal network access
- [ ] **Input sanitization**: Sanitize user-provided URLs

```typescript
// ✅ Good: Validate URL
const allowedDomains = ['api.example.com', 'cdn.example.com']
const url = new URL(userProvidedUrl)

if (!allowedDomains.includes(url.hostname)) {
  throw new Error('Invalid domain')
}

// ❌ Bad: Fetch any URL
const data = await fetch(userProvidedUrl) // DANGEROUS
```

## Additional Security Best Practices

### API Security

- [ ] **Rate limiting**: Prevent abuse and DDoS
- [ ] **Input validation**: Validate all input with Zod or similar
- [ ] **Output encoding**: Encode output to prevent XSS
- [ ] **CORS configuration**: Whitelist allowed origins
- [ ] **API versioning**: Version API to avoid breaking changes

```typescript
// Rate limiting with express-rate-limit
import rateLimit from 'express-rate-limit'

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // Limit each IP to 100 requests per windowMs
})

app.use('/api/', limiter)
```

### Authentication & Sessions

- [ ] **HttpOnly cookies**: Prevent XSS cookie theft
- [ ] **Secure cookies**: Send cookies only over HTTPS
- [ ] **SameSite cookies**: Prevent CSRF attacks
- [ ] **Session timeout**: Expire inactive sessions
- [ ] **Token expiration**: JWT tokens expire after reasonable time

```typescript
// Secure cookie configuration
res.cookie('session', token, {
  httpOnly: true, // Prevents JavaScript access
  secure: true, // HTTPS only
  sameSite: 'strict', // CSRF protection
  maxAge: 3600000, // 1 hour
})
```

### File Upload Security

- [ ] **File type validation**: Check file extensions and MIME types
- [ ] **File size limits**: Prevent large file attacks
- [ ] **Virus scanning**: Scan uploaded files
- [ ] **Storage location**: Store files outside webroot
- [ ] **Filename sanitization**: Remove special characters

```typescript
// File upload validation
const allowedTypes = ['image/jpeg', 'image/png', 'image/gif']
const maxSize = 5 * 1024 * 1024 // 5MB

if (!allowedTypes.includes(file.mimetype)) {
  throw new Error('Invalid file type')
}

if (file.size > maxSize) {
  throw new Error('File too large')
}
```

### Database Security

- [ ] **Least privilege**: Database user has minimum permissions
- [ ] **Prepared statements**: Use parameterized queries
- [ ] **Connection encryption**: Use SSL for database connections
- [ ] **Regular backups**: Automated, encrypted backups
- [ ] **Access control**: Restrict database access by IP

## Security Scanning Tools

```bash
# npm audit for dependency vulnerabilities
npm audit

# Snyk for comprehensive security scanning
npx snyk test

# eslint-plugin-security for code scanning
npm install --save-dev eslint-plugin-security

# OWASP Dependency Check
dependency-check --project myproject --scan .

# ZAP for penetration testing
# https://www.zaproxy.org/
```

## Security Headers Reference

```javascript
const securityHeaders = {
  'Content-Security-Policy': "default-src 'self'; script-src 'self' 'unsafe-inline'",
  'X-Frame-Options': 'DENY',
  'X-Content-Type-Options': 'nosniff',
  'Referrer-Policy': 'strict-origin-when-cross-origin',
  'Permissions-Policy': 'camera=(), microphone=(), geolocation=()',
  'Strict-Transport-Security': 'max-age=31536000; includeSubDomains; preload',
}
```

## Regular Security Maintenance

- [ ] **Weekly**: Run `npm audit` and fix vulnerabilities
- [ ] **Monthly**: Review and rotate API keys/secrets
- [ ] **Quarterly**: Penetration testing
- [ ] **Yearly**: Full security audit

---

**Remember**: Security is not a one-time task—it's an ongoing process!
