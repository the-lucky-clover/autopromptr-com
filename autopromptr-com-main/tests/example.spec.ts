import { test, expect } from '@playwright/test';

test('homepage loads and displays title', async ({ page }) => {
  await page.goto('/');

  // Check if the title is present
  await expect(page).toHaveTitle(/AutoPromptr/);

  // Take a screenshot
  await page.screenshot({ path: 'test-results/homepage.png', fullPage: true });

  // Check for main content
  const heading = page.locator('h1');
  await expect(heading).toContainText('AutoPromptr');

  // Check for description
  const description = page.locator('p');
  await expect(description).toContainText('Minimal app shell');
});

test('navigation and responsiveness', async ({ page }) => {
  await page.goto('/');

  // Set viewport to mobile
  await page.setViewportSize({ width: 375, height: 667 });

  // Take mobile screenshot
  await page.screenshot({ path: 'test-results/mobile-homepage.png', fullPage: true });

  // Reset to desktop
  await page.setViewportSize({ width: 1920, height: 1080 });

  // Take desktop screenshot
  await page.screenshot({ path: 'test-results/desktop-homepage.png', fullPage: true });
});