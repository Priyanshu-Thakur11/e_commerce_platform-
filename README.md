# ecommerce_platform 

1. The Core Problem Statement (Interview Frame)
Instead of just saying "I built an e-commerce app," you should frame it around Friction reduction, State integrity, and Security:

"Built a secure, low-latency cross-platform e-commerce platform that reduces user checkout drop-offs by solving the critical challenge of cart-to-checkout synchronization under unstable network environments. It also mitigates API abuse and unauthorized database queries by integrating client attestation (App Check) and isolating customer databases."

2. Key Engineering Challenges Solved (Your Talking Points)
🛡️ Challenge 1: App Integrity & Preventing API Abuse (Security)
Problem: Insecure Firestore database setup allowed open read/writes which leads to data leaks. Exposing backend database endpoints without device verification opens the app to bots or spoofed API requests.
Solution: You implemented strict Firestore Security Rules ensuring complete user isolation (users can only access documents matching their authenticated UID). You integrated Firebase App Check (using Play Integrity / DeviceCheck providers) and registered debug tokens for development to block unauthorized, off-app API calls.


⚙️ Challenge 2: Native Android Gradle & MultiDex Configurations (Build Engineering)
Problem: Integrating a full Firebase suite (Auth, Firestore, Cloud Messaging, Storage, App Check) exceeded Android’s native 64k method count limit and caused conflicts between different Google Play Services sub-packages.
Solution: You re-engineered build.gradle.kts to enable MultiDex support, added explicit permissions to AndroidManifest.xml (ensuring compatibility with Android 13+ runtime permissions for notifications), and utilized the Firebase BOM (Bill of Materials) to automatically align and resolve transitive dependencies.


💬 Challenge 3: Real-Time Bidirectional Support Messaging (Reactive Data Architecture)
Problem: Traditional customer support messaging is high-latency, forcing users to refresh pages, resulting in poor user engagement.
Solution: Designed a live messaging channel using Firestore Snapshot Streams. Optimized message writes using write batches to atomically update parent chat metadata (lastMessage, updatedAt) alongside child messages, and managed the UI scroll states dynamically to maintain auto-scrolling on new messages.
