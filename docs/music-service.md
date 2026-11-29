# SportShef Music

Independent music streaming service integrated into SportShef. Proposed architecture; not yet implemented.

## MVP
Licensed or commissioned tracks only; catalog, search, playlists, favorites, queue, streaming, mini-player, background playback and lock-screen controls. Start with workout-oriented playlists. Offline downloads, equalizer, recommendations and crossfade are later features subject to platform and rights constraints.

## Architecture
Flutter audio client (evaluate just_audio and audio_service); Supabase Auth and PostgreSQL for metadata, playlists and entitlements; private object storage and CDN with short-lived authorized media URLs. Backend validates territory, license period and user entitlement before playback. No public audio bucket. Admin ingestion portal with rights review and takedown workflow.

## Data model
Artists, albums, tracks, audio assets, rights grants (territories, start/end dates, streaming/offline permissions, master and composition clearance), playlists, playlist items, favorites, playback events and user entitlements. Enforce user-level access controls and minimize listening telemetry.

## Release gates
Obtain written rights for recordings and compositions, including interactive streaming in each launch territory; separate offline rights if offered. Establish royalty reporting, privacy policy, content moderation and takedown processes. Never import another streaming service's catalog without permission. Verify mobile background playback and audio interruptions on real devices. No audio catalog or licenses have been obtained yet.

## Initial decision
Start with independently licensed or commissioned workout music rather than a major-label catalog. Catalog size and budget require owner approval. Existing music screen is a UI prototype only.
