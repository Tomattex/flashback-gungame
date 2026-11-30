// Readable reference copy - original obfuscated name: §_-Zf§.§_-Pw§
package flint_twod_initializers
{
   import flint_twod_particles.Particle2D;
   import flint_common_particles.Particle;
   import flint_common_emitters.Emitter;
   import flint_common_initializers.InitializerBase;
   
   public class Rotation extends InitializerBase
   {
      
      private var _min:Number;
      
      private var _max:Number;
      
      public function Rotation(param1:Number = 0, param2:Number = NaN)
      {
         super();
         this.minAngle = param1;
         this.maxAngle = param2;
      }
      
      public function get minAngle() : Number
      {
         return this._min;
      }
      
      public function set minAngle(param1:Number) : void
      {
         this._min = param1;
      }
      
      public function get maxAngle() : Number
      {
         return this._max;
      }
      
      public function set maxAngle(param1:Number) : void
      {
         this._max = param1;
      }
      
      public function get angle() : Number
      {
         return this._min == this._max ? this._min : (this._max + this._min) / 2;
      }
      
      public function set angle(param1:Number) : void
      {
         this._max = this._min = param1;
      }
      
      override public function initialize(param1:Emitter, param2:Particle) : void
      {
         var _loc3_:Particle2D = Particle2D(param2);
         if(isNaN(this._max))
         {
            _loc3_.rotation += this._min;
         }
         else
         {
            _loc3_.rotation += this._min + Math.random() * (this._max - this._min);
         }
      }
   }
}

