/**
 * Shown only on the public demonstration (NEXT_PUBLIC_DEMO_MODE=true), so nobody mistakes the
 * invented sample listings for real services or the free server's cold start for an outage.
 */
export function DemoNotice({ enabled = process.env.NEXT_PUBLIC_DEMO_MODE === "true" }: { enabled?: boolean }) {
  if (!enabled) {
    return null;
  }
  return (
    <div role="note" aria-label="Demo notice" className="border-b border-amber-200 bg-amber-50 text-amber-900">
      <p className="mx-auto max-w-5xl px-4 py-2 text-sm sm:px-6">
        <strong className="font-semibold">Demo with invented sample data.</strong> These listings are not real
        services, so please do not contact or visit them. The free server sleeps when idle, so the first request can
        take up to a minute.
      </p>
    </div>
  );
}
