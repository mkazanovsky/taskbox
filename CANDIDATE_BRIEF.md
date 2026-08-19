# Taskbox — your task

**~40 minutes. Think aloud the whole time — how you get there matters more
than how far you get.**

## Situation

Taskbox is a production offline todo app (v1.2.0). Users are asking for one
thing:

> *"I want to use the same account on my phone and my tablet, and see the
> same todos everywhere. And it has to keep working offline — I'm on the
> subway half the day."*

The developer who owned the app has left the company. Before leaving he
started building sync — his work is in `lib/sync/`, wired to the switch at
the bottom of the main screen (off by default). The sync itself never
landed. Nobody has reviewed any of it.

## Your tasks, in order

**Task 1 — warm-up.** Implement `SyncHelpers.sameTodos`
(`lib/sync/sync_helpers.dart`). The spec is in its doc comment.

**Task 2 — the feature.** Implement `TodoSyncEngine.performSync`
(`lib/sync/todo_sync_engine.dart`) so the app delivers the product goal
above — right now it throws. Whatever the previous developer left is yours:
use it, change it, or ignore it; change anything else in the app you need.
Your call — just say it out loud.

**Task 3 — bonus.** Add the one automated test you'd trust most to guard
your sync.

You are not expected to get through all of this. Order matters; depth beats
speed; reasoning out loud beats silent code.

There is no real backend. `lib/sync/mock_api_client.dart` is an in-memory
fake server — treat it as the real API. You control its contract: add or
change endpoints as if you also owned the backend team.

## Rules

- **Think aloud.** Silent typing tells us nothing.
- You won't finish everything in 40 minutes — that's expected. Choose what
  matters first.
- Google, docs, StackOverflow — yes. AI assistants — no (please show AI
  autocomplete is off before we start).
- Some questions have no right answer. Say what you'd ask the product owner,
  pick a sensible default, move on.

## Run it

```bash
flutter pub get
flutter run   # Android emulator or iOS simulator
```
