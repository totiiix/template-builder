/** @type {import('next').NextConfig} */
const nextConfig = {
  // Enable React strict mode for highlighting potential problems
  reactStrictMode: true,

  // Internationalization configuration
  i18n: {
    locales: ['en', 'fr', 'es'],
    defaultLocale: 'en',
    localeDetection: true,
  },

  // Image optimization configuration
  images: {
    domains: [
      'example.com',
      'cdn.example.com',
      // Add your image domains here
    ],
    formats: ['image/avif', 'image/webp'],
    deviceSizes: [640, 750, 828, 1080, 1200, 1920, 2048, 3840],
    imageSizes: [16, 32, 48, 64, 96, 128, 256, 384],
  },

  // Headers for security and performance
  async headers() {
    return [
      {
        source: '/(.*)',
        headers: [
          {
            key: 'X-DNS-Prefetch-Control',
            value: 'on',
          },
          {
            key: 'Strict-Transport-Security',
            value: 'max-age=63072000; includeSubDomains; preload',
          },
          {
            key: 'X-Frame-Options',
            value: 'SAMEORIGIN',
          },
          {
            key: 'X-Content-Type-Options',
            value: 'nosniff',
          },
          {
            key: 'X-XSS-Protection',
            value: '1; mode=block',
          },
          {
            key: 'Referrer-Policy',
            value: 'strict-origin-when-cross-origin',
          },
          {
            key: 'Permissions-Policy',
            value: 'camera=(), microphone=(), geolocation=()',
          },
        ],
      },
    ]
  },

  // Redirects
  async redirects() {
    return [
      {
        source: '/old-page',
        destination: '/new-page',
        permanent: true,
      },
    ]
  },

  // Rewrites for API proxying
  async rewrites() {
    return [
      {
        source: '/api/:path*',
        destination: 'https://api.example.com/:path*',
      },
    ]
  },

  // Webpack configuration
  webpack: (config, { isServer }) => {
    // Custom webpack config
    if (!isServer) {
      // Client-side only configuration
      config.resolve.fallback = {
        ...config.resolve.fallback,
        fs: false,
        net: false,
        tls: false,
      }
    }

    return config
  },

  // Experimental features
  experimental: {
    // Enable Server Actions
    serverActions: true,
    // Enable optimizeCss (requires critters)
    optimizeCss: true,
    // Enable optimizePackageImports for better tree-shaking
    optimizePackageImports: ['@/components', 'lucide-react'],
  },

  // Compiler options
  compiler: {
    // Remove console logs in production
    removeConsole: process.env.NODE_ENV === 'production' ? {
      exclude: ['error', 'warn'],
    } : false,
  },

  // Environment variables exposed to the browser
  env: {
    CUSTOM_KEY: process.env.CUSTOM_KEY,
  },

  // Output configuration (for static export if needed)
  // output: 'export',

  // Disable powered-by header
  poweredByHeader: false,

  // Compress responses (enabled by default)
  compress: true,

  // Generate ETags for pages
  generateEtags: true,

  // Trailing slash configuration
  trailingSlash: false,

  // SWC minification (default in Next.js 13+)
  swcMinify: true,
}

module.exports = nextConfig
