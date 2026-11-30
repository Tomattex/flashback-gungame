// Readable reference copy - original obfuscated name: §_-FV§.§_-XL§
package flint_common_initializers
{
   import flint_common_particles.Particle;
   import flint_common_emitters.Emitter;
   
   public class InitializerBase implements Initializer
   {
      
      protected var _priority:int = 0;
      
      public function InitializerBase()
      {
         super();
      }
      
      public function get priority() : int
      {
         return this._priority;
      }
      
      public function set priority(param1:int) : void
      {
         this._priority = param1;
      }
      
      public function addedToEmitter(param1:Emitter) : void
      {
      }
      
      public function removedFromEmitter(param1:Emitter) : void
      {
      }
      
      public function initialize(param1:Emitter, param2:Particle) : void
      {
      }
   }
}

