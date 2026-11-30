// Readable reference copy - original obfuscated name: §_-8w§.§_-8i§
package flint_common_counters
{
   import flint_common_emitters.Emitter;
   
   public class ZeroCounter implements Counter
   {
      
      public function ZeroCounter()
      {
         super();
      }
      
      public function startEmitter(param1:Emitter) : uint
      {
         return 0;
      }
      
      public function updateEmitter(param1:Emitter, param2:Number) : uint
      {
         return 0;
      }
      
      public function stop() : void
      {
      }
      
      public function resume() : void
      {
      }
      
      public function get complete() : Boolean
      {
         return true;
      }
      
      public function get running() : Boolean
      {
         return false;
      }
   }
}

