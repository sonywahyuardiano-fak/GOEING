import { corsHeaders } from "../_shared/cors.ts";

const jsonHeaders = {
  ...corsHeaders,
  "Content-Type": "application/json",
};

function jsonResponse(body: Record<string, unknown>, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: jsonHeaders,
  });
}

Deno.serve(async (request: Request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return jsonResponse({ error: "Method not allowed." }, 405);
  }

  const apiKey = Deno.env.get("GEMINI_API_KEY");
  if (!apiKey) {
    return jsonResponse(
      { error: "Customer service belum dikonfigurasi oleh administrator." },
      503,
    );
  }

  let body: unknown;
  try {
    body = await request.json();
  } catch {
    return jsonResponse({ error: "Request body harus berupa JSON." }, 400);
  }

  const rawMessages = (body as { messages?: unknown } | null)?.messages;
  if (!Array.isArray(rawMessages) || rawMessages.length === 0) {
    return jsonResponse({ error: "Pesan chat tidak boleh kosong." }, 400);
  }
  if (rawMessages.length > 20) {
    return jsonResponse({ error: "Riwayat chat terlalu panjang." }, 400);
  }

  const messages: { role: "user" | "model"; parts: { text: string }[] }[] = [];
  for (const message of rawMessages) {
    if (
      typeof message !== "object" || message === null ||
      !("role" in message) || !("text" in message)
    ) {
      return jsonResponse({ error: "Format pesan tidak valid." }, 400);
    }
    const { role, text } = message as { role: unknown; text: unknown };
    if (
      (role !== "user" && role !== "model") ||
      typeof text !== "string" ||
      text.trim().length === 0 ||
      text.length > 2000
    ) {
      return jsonResponse({ error: "Format atau panjang pesan tidak valid." }, 400);
    }
    messages.push({ role, parts: [{ text: text.trim() }] });
  }
  if (messages[messages.length - 1].role !== "user") {
    return jsonResponse({ error: "Pesan terakhir harus berasal dari pengguna." }, 400);
  }

  const model = Deno.env.get("GEMINI_MODEL") ?? "gemini-3.8-flash";
  const endpoint =
    `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(model)}:generateContent`;
  let geminiResponse: Response;
  try {
    geminiResponse = await fetch(endpoint, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "x-goog-api-key": apiKey,
      },
      body: JSON.stringify({
        system_instruction: {
          parts: [{
            text:
              "Kamu adalah asisten customer service virtual GOEING, aplikasi pemesanan tiket bus. Jawab dalam Bahasa Indonesia dengan ramah, ringkas, dan jelas. Bantu pertanyaan umum tentang pencarian bus, pemesanan, pembayaran, tiket, dan refund. Kebijakan aplikasi saat ini menyebut estimasi refund 80%, tetapi jangan menjanjikan waktu atau jumlah pasti karena keputusan dan proses akhir ditangani admin. Kamu tidak bisa melihat atau mengubah data pesanan, pembayaran, atau akun pengguna. Jangan meminta kata sandi, OTP, atau data pembayaran sensitif. Jika perlu bantuan khusus pesanan, arahkan pengguna ke menu Riwayat dan hubungi admin/customer service resmi. Jika tidak yakin, katakan dengan jujur dan sarankan menghubungi admin.",
          }],
        },
        contents: messages,
        generationConfig: {
          temperature: 0.4,
          maxOutputTokens: 700,
        },
      }),
    });
  } catch {
    return jsonResponse({ error: "Layanan AI sedang tidak dapat dihubungi." }, 502);
  }

  if (!geminiResponse.ok) {
    console.error("Gemini request failed with status", geminiResponse.status);
    return jsonResponse({ error: "Gagal mendapatkan jawaban dari AI." }, 502);
  }

  const result = await geminiResponse.json();
  const reply = result?.candidates?.[0]?.content?.parts
    ?.map((part: { text?: unknown }) =>
      typeof part.text === "string" ? part.text : ""
    )
    .join("")
    .trim();
  if (!reply) {
    return jsonResponse({ error: "AI tidak memberikan jawaban." }, 502);
  }
  return jsonResponse({ reply });
});
