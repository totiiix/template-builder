# Mobile Stack Conventions

## Overview

Conventions for mobile development using React Native (with Expo) or Flutter.

---

# React Native (Expo) Conventions

## Project Structure

```
src/
├── app/                    # Expo Router pages (if using Expo Router)
│   ├── (tabs)/
│   │   ├── _layout.tsx
│   │   ├── index.tsx
│   │   └── profile.tsx
│   └── _layout.tsx
├── components/             # React components
│   ├── ui/
│   └── features/
├── hooks/                  # Custom hooks
│   └── useAuth.ts
├── navigation/             # Navigation (if using React Navigation)
│   └── AppNavigator.tsx
├── screens/                # Screen components
│   ├── HomeScreen.tsx
│   └── ProfileScreen.tsx
├── services/               # API services
│   └── api.ts
├── store/                  # State management (Zustand)
│   └── userStore.ts
├── theme/                  # Theme configuration
│   ├── colors.ts
│   └── typography.ts
├── types/                  # TypeScript types
│   └── index.ts
└── utils/                  # Utilities
    └── storage.ts
```

## Components

```tsx
// components/Button.tsx
import { Pressable, Text, StyleSheet } from 'react-native'

interface ButtonProps {
  onPress: () => void
  title: string
  variant?: 'primary' | 'secondary'
}

export function Button({ onPress, title, variant = 'primary' }: ButtonProps) {
  return (
    <Pressable
      style={[styles.button, styles[variant]]}
      onPress={onPress}
    >
      <Text style={styles.text}>{title}</Text>
    </Pressable>
  )
}

const styles = StyleSheet.create({
  button: {
    padding: 16,
    borderRadius: 8,
    alignItems: 'center',
  },
  primary: {
    backgroundColor: '#007AFF',
  },
  secondary: {
    backgroundColor: '#5856D6',
  },
  text: {
    color: '#FFFFFF',
    fontSize: 16,
    fontWeight: '600',
  },
})
```

## Navigation (Expo Router)

```tsx
// app/_layout.tsx
import { Stack } from 'expo-router'

export default function RootLayout() {
  return (
    <Stack>
      <Stack.Screen name="(tabs)" options={{ headerShown: false }} />
      <Stack.Screen name="modal" options={{ presentation: 'modal' }} />
    </Stack>
  )
}

// app/(tabs)/_layout.tsx
import { Tabs } from 'expo-router'
import { Ionicons } from '@expo/vector-icons'

export default function TabLayout() {
  return (
    <Tabs>
      <Tabs.Screen
        name="index"
        options={{
          title: 'Home',
          tabBarIcon: ({ color }) => (
            <Ionicons name="home" size={24} color={color} />
          ),
        }}
      />
      <Tabs.Screen
        name="profile"
        options={{
          title: 'Profile',
          tabBarIcon: ({ color }) => (
            <Ionicons name="person" size={24} color={color} />
          ),
        }}
      />
    </Tabs>
  )
}
```

## State Management (Zustand)

```typescript
// store/userStore.ts
import { create } from 'zustand'
import AsyncStorage from '@react-native-async-storage/async-storage'
import { persist, createJSONStorage } from 'zustand/middleware'

interface UserState {
  user: User | null
  token: string | null
  setUser: (user: User | null) => void
  setToken: (token: string | null) => void
  logout: () => void
}

export const useUserStore = create<UserState>()(
  persist(
    (set) => ({
      user: null,
      token: null,
      setUser: (user) => set({ user }),
      setToken: (token) => set({ token }),
      logout: () => set({ user: null, token: null }),
    }),
    {
      name: 'user-storage',
      storage: createJSONStorage(() => AsyncStorage),
    }
  )
)
```

## API Service

```typescript
// services/api.ts
import axios from 'axios'
import { useUserStore } from '@/store/userStore'

const API_URL = process.env.EXPO_PUBLIC_API_URL

export const api = axios.create({
  baseURL: API_URL,
})

// Add auth token to requests
api.interceptors.request.use((config) => {
  const token = useUserStore.getState().token
  if (token) {
    config.headers.Authorization = `Bearer ${token}`
  }
  return config
})
```

## Styling

```typescript
// theme/colors.ts
export const colors = {
  primary: '#007AFF',
  secondary: '#5856D6',
  success: '#34C759',
  danger: '#FF3B30',
  warning: '#FF9500',
  background: '#FFFFFF',
  text: '#000000',
  textSecondary: '#8E8E93',
} as const

// Use in components
import { colors } from '@/theme/colors'

const styles = StyleSheet.create({
  container: {
    backgroundColor: colors.background,
  },
  text: {
    color: colors.text,
  },
})
```

## Storage

```typescript
// utils/storage.ts
import AsyncStorage from '@react-native-async-storage/async-storage'

export const storage = {
  async getItem<T>(key: string): Promise<T | null> {
    const item = await AsyncStorage.getItem(key)
    return item ? JSON.parse(item) : null
  },

  async setItem<T>(key: string, value: T): Promise<void> {
    await AsyncStorage.setItem(key, JSON.stringify(value))
  },

  async removeItem(key: string): Promise<void> {
    await AsyncStorage.removeItem(key)
  },
}
```

---

# Flutter Conventions

## Project Structure

```
lib/
├── core/                   # Core functionality
│   ├── constants/
│   ├── theme/
│   └── utils/
├── data/                   # Data layer
│   ├── models/
│   ├── repositories/
│   └── services/
├── presentation/           # UI layer
│   ├── screens/
│   ├── widgets/
│   └── providers/
├── routes/                 # Navigation
│   └── app_router.dart
└── main.dart               # Entry point
```

## Widgets

```dart
// presentation/widgets/custom_button.dart
import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final ButtonVariant variant;

  const CustomButton({
    Key? key,
    required this.onPressed,
    required this.text,
    this.variant = ButtonVariant.primary,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: variant == ButtonVariant.primary
            ? Theme.of(context).primaryColor
            : Theme.of(context).colorScheme.secondary,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }
}

enum ButtonVariant { primary, secondary }
```

## State Management (Riverpod)

```dart
// presentation/providers/user_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:your_app/data/models/user.dart';

class UserNotifier extends StateNotifier<AsyncValue<User?>> {
  UserNotifier() : super(const AsyncValue.data(null));

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      // API call
      final user = await _authService.login(email, password);
      state = AsyncValue.data(user);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  void logout() {
    state = const AsyncValue.data(null);
  }
}

final userProvider = StateNotifierProvider<UserNotifier, AsyncValue<User?>>((ref) {
  return UserNotifier();
});
```

## Navigation (Go Router)

```dart
// routes/app_router.dart
import 'package:go_router/go_router.dart';
import 'package:your_app/presentation/screens/home_screen.dart';
import 'package:your_app/presentation/screens/profile_screen.dart';

final router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
  ],
);
```

## Theming

```dart
// core/theme/app_theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    primarySwatch: Colors.blue,
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      elevation: 0,
      backgroundColor: Colors.white,
      iconTheme: IconThemeData(color: Colors.black),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
      bodyLarge: TextStyle(fontSize: 16),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    primarySwatch: Colors.blue,
    scaffoldBackgroundColor: Colors.black,
    brightness: Brightness.dark,
  );
}
```

## Resources

### React Native
- [Expo Documentation](https://docs.expo.dev)
- [React Native Documentation](https://reactnative.dev)
- [Expo Router](https://docs.expo.dev/router/introduction/)

### Flutter
- [Flutter Documentation](https://docs.flutter.dev)
- [Riverpod Documentation](https://riverpod.dev)
- [Go Router Documentation](https://pub.dev/packages/go_router)
