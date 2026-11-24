# goeing

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Gemini Customer Service

The customer service chat uses a Supabase Edge Function as a secure proxy.
Keep the Gemini API key on the server; do not add it to Flutter code or app
build settings.

1. Link the Supabase CLI to the project from this repository root:
   `supabase link --project-ref <your-project-ref>`
2. Set the Gemini key as a Supabase secret:
   `supabase secrets set GEMINI_API_KEY=<your-gemini-api-key>`
3. Optionally select a Gemini model (defaults to `gemini-3.8-flash`):
   `supabase secrets set GEMINI_MODEL=<model-name>`
4. Deploy the function:
   `supabase functions deploy customer-service`

The chat entry point is the support icon on the customer home screen. The
function only answers general GOEING questions and cannot access or change a
customer's booking.
