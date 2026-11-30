// Readable reference copy - original obfuscated name: §_-FV§.§_-Dv§
package flint_common_initializers
{
   import flint_common_particles.Particle;
   import flint_common_emitters.Emitter;
   
   public class Lifetime extends InitializerBase
   {
      
      private var _max:Number;
      
      private var _min:Number;
      
      public function Lifetime(param1:Number = 1.7976931348623157e+308, param2:Number = NaN)
      {
         super();
         this._max = param2;
         this._min = param1;
      }
      
      public function get minLifetime() : Number
      {
         return this._min;
      }
      
      public function set minLifetime(param1:Number) : void
      {
         this._min = param1;
      }
      
      public function get maxLifetime() : Number
      {
         return this._max;
      }
      
      public function set maxLifetime(param1:Number) : void
      {
         this._max = param1;
      }
      
      public function get lifetime() : Number
      {
         return this._min == this._max ? this._min : (this._max + this._min) * 0.5;
      }
      
      public function set lifetime(param1:Number) : void
      {
         this._max = this._min = param1;
      }
      
      override public function initialize(param1:Emitter, param2:Particle) : void
      {
         if(isNaN(this._max))
         {
            param2.lifetime = this._min;
         }
         else
         {
            param2.lifetime = this._min + Math.random() * (this._max - this._min);
         }
      }
   }
}

