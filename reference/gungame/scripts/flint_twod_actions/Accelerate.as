// Readable reference copy - original obfuscated name: §_-DB§.§_-Nm§
package flint_twod_actions
{
   import flint_twod_particles.Particle2D;
   import flint_common_particles.Particle;
   import flint_common_emitters.Emitter;
   import flint_common_actions.ActionBase;
   
   public class Accelerate extends ActionBase
   {
      
      private var _x:Number;
      
      private var _y:Number;
      
      public function Accelerate(param1:Number = 0, param2:Number = 0)
      {
         super();
         this.x = param1;
         this.y = param2;
      }
      
      public function get x() : Number
      {
         return this._x;
      }
      
      public function set x(param1:Number) : void
      {
         this._x = param1;
      }
      
      public function get y() : Number
      {
         return this._y;
      }
      
      public function set y(param1:Number) : void
      {
         this._y = param1;
      }
      
      override public function update(param1:Emitter, param2:Particle, param3:Number) : void
      {
         var _loc4_:Particle2D = null;
         _loc4_ = Particle2D(param2);
         _loc4_.velX += this._x * param3;
         _loc4_.velY += this._y * param3;
      }
   }
}

