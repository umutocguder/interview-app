<!-- Created by 11Hopem -->
# 11Interviews

Practice app for technical interviews: question bank (iOS, Android, frontend, backend, system design, algorithms), timed mock interviews and progress tracking across devices. Clients for iOS, Android and web share one Supabase backend.

## Run

```bash
cd backend && supabase start && supabase db reset   # migrations and first questions
cd web && npm install && npm run dev                # http://localhost:3000
```

- **iOS:** open `ios/InterviewApp.xcodeproj` in Xcode.
- **Android:** open `android/` in Android Studio.

`supabase db reset` erases the local database; never point it at the live project.

---
Created by [11Hopem](https://11hopem.com) · Copyright (c) 2026 11Hopem. All rights reserved.
