/// Base URL of the webtoapp-sync Cloudflare Worker backend.
///
/// Override at build/run time with:
///   --dart-define=SYNC_API_BASE_URL=https://your-worker.workers.dev
const String syncApiBaseUrl = String.fromEnvironment(
  'SYNC_API_BASE_URL',
  defaultValue: 'https://webtoapp-sync.yuehongzhang002.workers.dev',
);
