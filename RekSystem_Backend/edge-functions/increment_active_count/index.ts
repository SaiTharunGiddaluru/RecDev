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
        const { thread_id, action } = await req.json()
        if (!thread_id || !['join', 'leave'].includes(action)) {
            throw new Error('Invalid request parameters')
        }

        const supabaseAdmin = createClient(
            Deno.env.get('SUPABASE_URL') ?? '',
            Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
        )

        // We can use a direct RPC call if defined, but doing atomic read/write here
        // for simplicity. Note: In high traffic, an RPC (Database Function) is strictly better.
        // Calling an RPC `increment_active_count` is the standard Supabase way.

        // We'll execute an RPC call to safely increment/decrement
        const { error } = await supabaseAdmin.rpc('adjust_thread_active_count', {
            p_thread_id: thread_id,
            p_amount: action === 'join' ? 1 : -1
        })

        if (error) {
            // If RPC doesn't exist, fallback to standard fetch (non-atomic prone to race conditions, but works for demo)
            const { data: thread } = await supabaseAdmin.from('threads').select('active_count').eq('id', thread_id).single()
            const currentCount = thread?.active_count || 0
            const newCount = Math.max(0, action === 'join' ? currentCount + 1 : currentCount - 1)

            await supabaseAdmin.from('threads').update({ active_count: newCount }).eq('id', thread_id)
        }

        return new Response(
            JSON.stringify({ success: true, thread_id, action }),
            { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 200 }
        )
    } catch (error: any) {
        return new Response(
            JSON.stringify({ error: error.message }),
            { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 400 }
        )
    }
})
