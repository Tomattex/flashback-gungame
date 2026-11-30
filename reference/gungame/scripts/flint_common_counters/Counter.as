// Readable reference copy - original obfuscated name: §_-8w§.§_-ik§
package flint_common_counters
{
   import flint_common_emitters.Emitter;
   
   public interface Counter
   {
      
      function startEmitter(param1:Emitter) : uint;
      
      function updateEmitter(param1:Emitter, param2:Number) : uint;
      
      function stop() : void;
      
      function resume() : void;
      
      function get complete() : Boolean;
      
      function get running() : Boolean;
   }
}

