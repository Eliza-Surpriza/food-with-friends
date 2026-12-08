# GitHub Pages and Supabase AI deployment

## Summary

GitHub Pages serves the static Next.js site. A GitHub Actions workflow deploys `supabase/functions/search` to the hosted Supabase project when its code changes on `main`. The site build gets the public function URL from the `SUPABASE_PROJECT_ID` repository variable. OpenAI credentials remain in Supabase Function Secrets.

## One-time setup

1. Create or select the hosted Supabase project that will serve the shared catalog and search function. The project ID is the reference in its project URL, before `.supabase.co`.
2. In GitHub, open **Settings → Secrets and variables → Actions** and add:
   - **Variable** `SUPABASE_PROJECT_ID` with the hosted project reference.
   - **Secret** `SUPABASE_ACCESS_TOKEN` with a Supabase personal access token allowed to deploy this project.
3. In the Supabase Dashboard, open **Edge Functions → Secrets** and add both `OPENAI_API_KEY` and `OPENAI_MODEL`. Set `OPENAI_MODEL` to a model available to your OpenAI API project that supports the Responses API Structured Outputs used by this function (for example, `gpt-6-luna`). Do not put the API key in the repository, GitHub Pages build variables, or browser code.
4. Apply the repository's database migrations to the hosted project, then import the desired restaurant catalog SQL files from `supabase/review-data` into its SQL Editor in their documented order. Deploying the function alone does not create the database schema or catalog rows.
5. Confirm GitHub Pages is enabled for the repository and uses the **GitHub Actions** build and deployment source.

## Deployments

- Pushing to `main` builds and publishes the website. Its search endpoint is `https://<SUPABASE_PROJECT_ID>.supabase.co/functions/v1/search`.
- Changes under `supabase/functions/search`, `supabase/config.toml`, or this workflow deploy the Edge Function. The function can also be deployed manually with **Actions → Deploy Supabase Search Function → Run workflow**.
- The function uses `withSupabase`, which handles browser CORS preflight requests. It is a public search endpoint; CORS is not authentication or a substitute for request and cost controls.
- Supabase's hosted runtime supplies its Supabase URL and keys to `withSupabase`. The OpenAI key must be present as a Supabase Function Secret before AI search can run.

## Local development

For local Edge Function development, copy `supabase/functions/.env.example` to `supabase/functions/.env`, set both `OPENAI_API_KEY` and `OPENAI_MODEL`, and keep `.env` out of Git. The hosted project uses its separate Dashboard secrets.

## Acceptance checks

- The Pages deployment contains the hosted Supabase search URL in the built app.
- A push that changes the search function deploys it to the selected hosted project.
- Search requests return catalog-backed results when the hosted database has published catalog records and both `OPENAI_API_KEY` and `OPENAI_MODEL` are configured.
- The OpenAI key is not present in the repository or static site assets.
- If the function or AI provider is unavailable, the site shows its existing retry-later error state.

## Edit history

- 2026-12-01 00:10 MST — Added deployment setup for GitHub Pages and automatic Supabase search-function publishing; documented required repository settings, hosted secrets, database/catalog setup, and local key handling.
- 2026-12-01 15:42 MST — Documented the required `OPENAI_MODEL` secret alongside `OPENAI_API_KEY` after troubleshooting showed the deployed function requires both.
