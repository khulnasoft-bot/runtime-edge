import { createClient } from "npm:@khulnasoft/khulnasoft-js@2.42.0";
console.log(typeof createClient);
Deno.serve((_req) => new Response("Hello, world"));
