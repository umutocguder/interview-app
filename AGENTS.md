# 11 Interview (Mülakat Hazırlık ve Simülasyon) Mimarisi ve Kuralları

Bu proje; iOS, Android ve Web platformlarında çalışan, paylaşılan **Supabase** backend mimarisine sahip modern bir **Mülakat Hazırlık ve Simülasyon** uygulamasıdır.

## 🏗️ Teknoloji Yığını ve Platformlar
- **Ortak Backend (`backend/`):** Supabase (PostgreSQL 15+, Supabase Auth, Row Level Security, RPC functions, Realtime).
- **iOS Platformu (`ios/`):** Swift 5.10+, SwiftUI, iOS 17+ hedefi, `@Observable` Observation framework, Swift Concurrency (`async/await`), Clean Architecture.
- **Android Platformu (`android/`):** Kotlin, Jetpack Compose, Material 3, Coroutines/StateFlow, MVVM mimarisi.
- **Web Platformu (`web/`):** Next.js 15+ (App Router), React 19, TypeScript, Tailwind CSS.

## 🔒 Geliştirme ve Otomasyon Prensipleri

## Ortak kurallar
Dil, test, imza, dal, commit, yayın ve güvenlik kuralları bütün projelerde aynıdır: önce `/Users/umut/AGENTS.md` dosyasını oku.
İş `dev` dalında yapılır, `master` yalnız yayınlanan sürümdür: `/Users/umut/ai-context/kurallar/git-ve-yayin.md`.
