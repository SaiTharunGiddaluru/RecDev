import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  // Handle CORS preflight
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_ANON_KEY') ?? '',
      { global: { headers: { Authorization: req.headers.get('Authorization')! } } }
    )

    // Verify user is authenticated
    const { data: { user }, error: authError } = await supabaseClient.auth.getUser()
    if (authError || !user) throw new Error('Unauthorized')

    // Fetch user's completed media to calculate drift
    const { data: library, error: libError } = await supabaseClient
      .from('user_library')
      .select('media_id, media(genre, themes)')
      .eq('user_id', user.id)
      .eq('status', 'completed')

    if (libError) throw libError

    // Simple Drift Engine Logic (Simulated)
    // 1. Calculate stability based on the number of identical genres
    // 2. Determine drift direction based on recent themes vs historical
    // For this implementation, we calculate a baseline metric.
    
    let stability_score = 100
    let drift_direction = "Stable"
    let week_delta = 0

    if (library && library.length > 0) {
      const genres = library.map((item: any) => item.media?.genre).filter(Boolean)
      const uniqueGenres = new Set(genres).size
      stability_score = Math.max(0, 100 - (uniqueGenres * 5)) // More variation = lower stability
      
      const themes = library.flatMap((item: any) => item.media?.themes || [])
      drift_direction = themes.length > 0 ? themes[themes.length - 1] : "Explorative"
      week_delta = (Math.random() * 10) - 5 // Simulated weekly delta (-5 to +5)
    }

    // Upsert drift metrics using Service Role (since RLS blocks users from writing directly)
    const supabaseAdmin = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    const { error: upsertError } = await supabaseAdmin
      .from('drift_metrics')
      .upsert({
        user_id: user.id,
        stability_score: parseFloat(stability_score.toFixed(2)),
        drift_direction,
        week_delta: parseFloat(week_delta.toFixed(2)),
        calculated_at: new Date().toISOString()
      }, { onConflict: 'user_id, calculated_at' })

    if (upsertError) throw upsertError

    return new Response(
      JSON.stringify({ success: true, stability_score, drift_direction, week_delta }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 200 }
    )

  } catch (error: any) {
    return new Response(
      JSON.stringify({ error: error.message }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 400 }
    )
  }
})
