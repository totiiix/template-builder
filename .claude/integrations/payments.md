# Payments Integration Guide (Stripe)

Complete setup guide for integrating Stripe payments into your application.

## Installation

```bash
npm install stripe @stripe/stripe-js @stripe/react-stripe-js
```

## Environment Variables

```bash
# .env.local
STRIPE_SECRET_KEY="sk_test_xxxxx"  # Server-side only
NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY="pk_test_xxxxx"  # Client-side
STRIPE_WEBHOOK_SECRET="whsec_xxxxx"  # For webhooks
```

## Server Setup

```typescript
// lib/stripe.ts
import Stripe from 'stripe'

export const stripe = new Stripe(process.env.STRIPE_SECRET_KEY!, {
  apiVersion: '2023-10-16',
  typescript: true,
})
```

## One-Time Payment

### Create Payment Intent (API Route)

```typescript
// app/api/create-payment-intent/route.ts
import { NextRequest, NextResponse } from 'next/server'
import { stripe } from '@/lib/stripe'

export async function POST(req: NextRequest) {
  try {
    const { amount } = await req.json()

    const paymentIntent = await stripe.paymentIntents.create({
      amount: amount * 100, // Convert to cents
      currency: 'usd',
      automatic_payment_methods: {
        enabled: true,
      },
    })

    return NextResponse.json({
      clientSecret: paymentIntent.client_secret,
    })
  } catch (error) {
    return NextResponse.json(
      { error: 'Payment intent creation failed' },
      { status: 500 }
    )
  }
}
```

### Checkout Form Component

```typescript
'use client'

import { useState, useEffect } from 'react'
import {
  PaymentElement,
  useStripe,
  useElements,
  Elements,
} from '@stripe/react-stripe-js'
import { loadStripe } from '@stripe/stripe-js'

const stripePromise = loadStripe(
  process.env.NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY!
)

function CheckoutForm({ amount }: { amount: number }) {
  const stripe = useStripe()
  const elements = useElements()
  const [error, setError] = useState<string>()
  const [processing, setProcessing] = useState(false)

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()

    if (!stripe || !elements) return

    setProcessing(true)

    const { error } = await stripe.confirmPayment({
      elements,
      confirmParams: {
        return_url: `${window.location.origin}/payment-success`,
      },
    })

    if (error) {
      setError(error.message)
      setProcessing(false)
    }
  }

  return (
    <form onSubmit={handleSubmit}>
      <PaymentElement />
      {error && <div className="error">{error}</div>}
      <button disabled={!stripe || processing}>
        {processing ? 'Processing...' : `Pay $${amount}`}
      </button>
    </form>
  )
}

export function CheckoutPage({ amount }: { amount: number }) {
  const [clientSecret, setClientSecret] = useState('')

  useEffect(() => {
    fetch('/api/create-payment-intent', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ amount }),
    })
      .then((res) => res.json())
      .then((data) => setClientSecret(data.clientSecret))
  }, [amount])

  if (!clientSecret) return <div>Loading...</div>

  return (
    <Elements stripe={stripePromise} options={{ clientSecret }}>
      <CheckoutForm amount={amount} />
    </Elements>
  )
}
```

## Subscription Payments

### Create Checkout Session

```typescript
// app/api/create-checkout-session/route.ts
import { NextRequest, NextResponse } from 'next/server'
import { stripe } from '@/lib/stripe'

export async function POST(req: NextRequest) {
  try {
    const { priceId, userId } = await req.json()

    const session = await stripe.checkout.sessions.create({
      mode: 'subscription',
      payment_method_types: ['card'],
      line_items: [
        {
          price: priceId,
          quantity: 1,
        },
      ],
      success_url: `${req.headers.get('origin')}/success?session_id={CHECKOUT_SESSION_ID}`,
      cancel_url: `${req.headers.get('origin')}/pricing`,
      client_reference_id: userId,
      customer_email: userEmail,
    })

    return NextResponse.json({ sessionId: session.id })
  } catch (error) {
    return NextResponse.json(
      { error: 'Checkout session creation failed' },
      { status: 500 }
    )
  }
}
```

### Subscription Button

```typescript
'use client'

import { loadStripe } from '@stripe/stripe-js'

const stripePromise = loadStripe(
  process.env.NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY!
)

export function SubscribeButton({
  priceId,
  userId,
}: {
  priceId: string
  userId: string
}) {
  const handleSubscribe = async () => {
    const res = await fetch('/api/create-checkout-session', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ priceId, userId }),
    })

    const { sessionId } = await res.json()
    const stripe = await stripePromise

    await stripe?.redirectToCheckout({ sessionId })
  }

  return <button onClick={handleSubscribe}>Subscribe</button>
}
```

## Webhooks (Critical for Production)

### Webhook Handler

```typescript
// app/api/webhooks/stripe/route.ts
import { NextRequest, NextResponse } from 'next/server'
import { stripe } from '@/lib/stripe'
import { headers } from 'next/headers'
import { prisma } from '@/lib/prisma'

export async function POST(req: NextRequest) {
  const body = await req.text()
  const signature = headers().get('stripe-signature')!

  let event

  try {
    event = stripe.webhooks.constructEvent(
      body,
      signature,
      process.env.STRIPE_WEBHOOK_SECRET!
    )
  } catch (err) {
    return NextResponse.json(
      { error: 'Webhook signature verification failed' },
      { status: 400 }
    )
  }

  // Handle the event
  switch (event.type) {
    case 'checkout.session.completed': {
      const session = event.data.object

      // Update user subscription in database
      await prisma.user.update({
        where: { id: session.client_reference_id! },
        data: {
          subscriptionId: session.subscription as string,
          subscriptionStatus: 'active',
        },
      })
      break
    }

    case 'customer.subscription.updated': {
      const subscription = event.data.object

      await prisma.user.update({
        where: { subscriptionId: subscription.id },
        data: {
          subscriptionStatus: subscription.status,
        },
      })
      break
    }

    case 'customer.subscription.deleted': {
      const subscription = event.data.object

      await prisma.user.update({
        where: { subscriptionId: subscription.id },
        data: {
          subscriptionStatus: 'canceled',
          subscriptionId: null,
        },
      })
      break
    }

    case 'invoice.payment_failed': {
      const invoice = event.data.object

      // Notify user of failed payment
      console.log('Payment failed for invoice:', invoice.id)
      // Send email notification
      break
    }

    default:
      console.log(`Unhandled event type: ${event.type}`)
  }

  return NextResponse.json({ received: true })
}

// IMPORTANT: Disable body parsing for webhooks
export const config = {
  api: {
    bodyParser: false,
  },
}
```

### Setup Webhook in Stripe Dashboard

1. Go to Stripe Dashboard → Developers → Webhooks
2. Add endpoint: `https://yourdomain.com/api/webhooks/stripe`
3. Select events to listen for:
   - `checkout.session.completed`
   - `customer.subscription.created`
   - `customer.subscription.updated`
   - `customer.subscription.deleted`
   - `invoice.payment_succeeded`
   - `invoice.payment_failed`

## Customer Portal (Manage Subscriptions)

```typescript
// app/api/create-portal-session/route.ts
import { NextRequest, NextResponse } from 'next/server'
import { stripe } from '@/lib/stripe'

export async function POST(req: NextRequest) {
  try {
    const { customerId } = await req.json()

    const session = await stripe.billingPortal.sessions.create({
      customer: customerId,
      return_url: `${req.headers.get('origin')}/account`,
    })

    return NextResponse.json({ url: session.url })
  } catch (error) {
    return NextResponse.json(
      { error: 'Portal session creation failed' },
      { status: 500 }
    )
  }
}
```

```typescript
// Component
export function ManageSubscriptionButton({ customerId }: { customerId: string }) {
  const handleClick = async () => {
    const res = await fetch('/api/create-portal-session', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ customerId }),
    })

    const { url } = await res.json()
    window.location.href = url
  }

  return <button onClick={handleClick}>Manage Subscription</button>
}
```

## Prisma Schema

```prisma
model User {
  id                 String   @id @default(cuid())
  email              String   @unique
  stripeCustomerId   String?  @unique
  subscriptionId     String?  @unique
  subscriptionStatus String?  // active, canceled, past_due, etc.
  priceId            String?  // Which plan they're on
  createdAt          DateTime @default(now())
  updatedAt          DateTime @updatedAt
}
```

## Pricing Plans

```typescript
// lib/pricing.ts
export const PRICING_PLANS = {
  free: {
    name: 'Free',
    price: 0,
    priceId: null,
    features: ['Feature 1', 'Feature 2'],
  },
  pro: {
    name: 'Pro',
    price: 19,
    priceId: 'price_xxxxx', // From Stripe Dashboard
    features: ['All Free features', 'Feature 3', 'Feature 4'],
  },
  enterprise: {
    name: 'Enterprise',
    price: 99,
    priceId: 'price_yyyyy',
    features: ['All Pro features', 'Feature 5', 'Dedicated support'],
  },
}
```

## Testing

```bash
# Test mode cards
4242 4242 4242 4242  # Success
4000 0000 0000 9995  # Declined
4000 0027 6000 3184  # 3D Secure required

# Stripe CLI for webhook testing
stripe listen --forward-to localhost:3000/api/webhooks/stripe
stripe trigger payment_intent.succeeded
```

## Best Practices

- [ ] Always use webhooks for subscription state
- [ ] Never trust client-side payment confirmation
- [ ] Store subscription data in your database
- [ ] Handle failed payments gracefully
- [ ] Implement retry logic for failed webhooks
- [ ] Use idempotency keys for creating charges
- [ ] Log all payment events
- [ ] Test in test mode thoroughly before going live
- [ ] Comply with PCI requirements (Stripe handles most)

---

**Resources**:
- [Stripe Documentation](https://stripe.com/docs)
- [Stripe Testing Cards](https://stripe.com/docs/testing)
- [Stripe Webhook Best Practices](https://stripe.com/docs/webhooks/best-practices)
