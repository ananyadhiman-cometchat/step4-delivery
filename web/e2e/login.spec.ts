import { test, expect } from '@playwright/test';

// ---------------------------------------------------------------------------
// @smoke — happy-path login gate (only this test is gated at boot)
// ---------------------------------------------------------------------------
test('login as customer and see dashboard @smoke', async ({ page }) => {
  await page.goto('/login');

  // Fill credentials via demo quick-fill button
  await page.click('[data-testid="demo-fill-customer"]');

  // Verify fields are pre-filled
  await expect(page.locator('[data-testid="email-input"]')).not.toHaveValue('');
  await expect(page.locator('[data-testid="password-input"]')).not.toHaveValue('');

  // Submit login
  await page.click('[data-testid="login-submit"]');

  // Dashboard should render (URL changes to /dashboard)
  await expect(page).toHaveURL(/dashboard/, { timeout: 10_000 });

  // Navbar with brand should appear
  await expect(page.locator('nav')).toBeVisible();
});

// ---------------------------------------------------------------------------
// Non-smoke negative tests — may be transient, must NOT carry @smoke
// ---------------------------------------------------------------------------
test('shows error on invalid credentials', async ({ page }) => {
  await page.goto('/login');
  await page.fill('[data-testid="email-input"]', 'nobody@del.io');
  await page.fill('[data-testid="password-input"]', 'WrongPassword!');
  await page.click('[data-testid="login-submit"]');

  // Expect an error message (not a redirect)
  await expect(page.locator('.alert-error')).toBeVisible({ timeout: 8_000 });
  await expect(page).toHaveURL(/login/);
});

test('redirects unauthenticated user from dashboard to login', async ({ page }) => {
  // Clear any existing session
  await page.context().clearCookies();
  await page.evaluate(() => localStorage.clear());

  await page.goto('/dashboard');
  await expect(page).toHaveURL(/login/, { timeout: 5_000 });
});

test('demo fill buttons populate email and password', async ({ page }) => {
  await page.goto('/login');

  const roles = ['admin', 'dispatcher', 'courier', 'customer'];
  for (const role of roles) {
    await page.click(`[data-testid="demo-fill-${role}"]`);
    const emailValue = await page.locator('[data-testid="email-input"]').inputValue();
    expect(emailValue).toBeTruthy();
    expect(emailValue).toContain('@del.io');
  }
});
