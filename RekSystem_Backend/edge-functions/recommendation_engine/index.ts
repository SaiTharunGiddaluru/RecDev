import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
    if (req.method === 'OPTIONS') {
        return new Response('ok', { headers: corsHeaders })
    }

    try {
        const supabaseClient = createClient(
            Deno.env.get('SUPABASE_URL') ?? '',
            Deno.env.get('SUPABASE_ANON_KEY') ?? '',
            { global: { headers: { Authorization: req.headers.get('Authorization')! } } }
        )

        // Authenticate
        const { data: { user }, error: authError } = await supabaseClient.auth.getUser()
        if (authError || !user) throw new Error('Unauthorized')

        // 1. Get user library to find themes they like and media they already have
        const { data: library } = await supabaseClient
            .from('user_library')
            .select('media_id, media(themes)')
            .eq('user_id', user.id)

        const userMediaIds = new Set(library?.map(item => item.media_id) || [])

        // Extract unique themes from the user's library
        const userThemes = Array.from(new Set(
            library?.flatMap((item: any) => item.media?.themes || []) || []
        ))

        // 2. Query media table using Service Role (to get access to all public media if needed)
        // or just anon client since media is world-readable
        let query = supabaseClient.from('media').select('*')

        if (userThemes.length > 0) {
            // Use Postgres overlaps operator (&&) for arrays if supported by PostgREST,
            // or simply filter in JS for now (demo scale)
            // query = query.contains('themes', [userThemes[0]]) 
        }

        query = query.limit(50)

        const { data: allMedia, error: mediaError } = await query
        if (mediaError) throw mediaError

        // 3. Filter out media already in library and rank by theme overlap
        const recommendations = allMedia
            ?.filter(item => !userMediaIds.has(item.id))
            .map(item => {
                const itemThemes = item.themes || []
                // Calculate match score based on common themes
                const overlap = itemThemes.filter((t: string) => userThemes.includes(t)).length
                return {
                    ...item,
                    match_score: overlap + 1 // Base score of 1
                }
            })
            .sort((a, b) => b.match_score - a.match_score)
            .slice(0, 20) // Top 20

        return new Response(
            JSON.stringify({ recommendations }),
            { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 200 }
        )
    } catch (error: any) {
        return new Response(
            JSON.stringify({ error: error.message }),
            { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 400 }
        )
    }
})
