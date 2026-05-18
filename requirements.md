GoKollab Interview Question
Problem Statement - Objective
Design an extensible, mobile-first, and offline-capable Gamification Engine for the GoKollab Flutter app using mock data. The system must handle XP, levels, streaks, badges, and leaderboards across various social and learning contexts with real-time-like, event-driven state updates and optimistic UI.
System Requirements
Functional Requirements
XP and Leveling: Implement a system where users earn XP through specific actions (e.g., lesson_completed, comment_created) to progress through defined levels.
Streaks Tracking: Accurately track and maintain daily streaks (e.g., daily_login), including reliable time-zone-based reset logic and support for streak freezes.
Badge Earning System: Define multiple badge categories (learning, community, project, mentor, streak) and track user progress towards unlocking them, rewarding XP upon completion.
Challenge Management: Support time-bound or target-based challenges with clear progress tracking and defined XP rewards upon completion.
Real-time and Multi-Scope Leaderboards: Display leaderboards that rank users by XP, supporting different scopes (e.g., global, team, and project) with near real-time updates.
Comprehensive Dashboard: Provide a single view for users to track their current XP, level, next-level goal, current/best streak, and recent event history.
Event-Driven State Updates: Process user actions (e.g., lesson_completed, post_created) as discrete events through a decoupled rules engine to calculate and update the gamification state (XP, levels, badges).
Offline Synchronization: Allow users to complete activities and accrue gamification events offline, with a reliable event queuing/replay mechanism to sync and resolve conflicts upon reconnection.
Non-Functional Requirements
Idempotency and Consistency: The rules engine must ensure that processing the same event multiple times (e.g., due to network retries) does not result in duplicate state changes (idempotent updates).
Optimistic UI: Implement an optimistic UI to provide instant feedback on gamification state changes, with a robust rollback mechanism in case of server-side conflict or failure.
Scalability and Performance: The system must efficiently handle a large volume of concurrent events and support performant rendering for large-scale leaderboards with pagination and lazy loading.
Reliability: Ensure offline-first reliability through local caching and an event queuing/replay mechanism to prevent data loss or inconsistencies.
Responsive UX/Animations: Provide a responsive, animated user interface with performant, non-blocking animations for all key state transitions (XP gain, level up), while respecting accessibility settings.
Decoupled Architecture: The gamification rules engine must be highly decoupled from the core application logic to allow for easy modification and expansion of reward rules.

Mock Data Model for Gamification


GamificationProfile {
 userId: string
 level: number
 currentXp: number
 nextLevelXp: number
 currentStreak: number
 bestStreak: number
 streakFreezeCount: number
}



Badge {
 id: string
 title: string
 category: learning | community | project | mentor | streak
 progress: number
 isUnlocked: boolean
 rewardXp: number
 unlockedAt?: timestamp
}



LeaderboardEntry {
 userId: string
 userName: string
 avatarUrl: string
 rank: number
 xp: number
 change: up | down | same
}



Challenge {
 id: string
 title: string
 description: string
 progress: number
 target: number
 rewardXp: number
 isCompleted: boolean
}



GamificationEvent {
 id: string
 type: lesson_completed | comment_created | post_created | peer_review | task_completed | daily_login
 createdAt: timestamp
 metadata: map<string, dynamic>



Architecture Questions
Propose a scalable Flutter architecture (e.g., clean architecture, feature-first) and justify your choice of state management (Riverpod, Bloc).
Detail the separation of concerns between UI, domain logic, rules engine, and local caching.

Rules Engine and State Management
Design a decoupled rules engine to convert events into XP/badges, ensuring idempotency and supporting optimistic updates/rollbacks.

Leaderboard and UI Performance
Implement efficient leaderboard rendering with pagination, lazy loading, and pinned user rows while preventing unnecessary rebuilds.

Offline-First Design
Define a local caching strategy and an event queuing/replay mechanism to handle offline progress and data conflicts.

Animation and UX Design
Architect performant animations for XP/level transitions that respect accessibility settings and minimize widget rebuilds.

Testing and Reliability
Detail testing strategies for the rules engine, offline queue, and edge cases like time-zone-based streak resets.


