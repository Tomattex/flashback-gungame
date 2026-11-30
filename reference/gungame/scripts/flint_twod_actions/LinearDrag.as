// Readable reference copy - original obfuscated name: §_-DB§.§_-f4§
package flint_twod_actions
{
   import flint_twod_particles.Particle2D;
   import flint_common_particles.Particle;
   import flint_common_emitters.Emitter;
   import flint_common_actions.ActionBase;
   
   public class LinearDrag extends ActionBase
   {
      
      private var _drag:Number;
      
      public function LinearDrag(param1:Number = 0)
      {
         super();
         this.linearDragAmount = param1;
      }
      
      public function get linearDragAmount() : Number
      {
         return this._drag;
      }
      
      public function set linearDragAmount(param1:Number) : void
      {
         this._drag = param1;
      }
      
      override public function update(param1:Emitter, param2:Particle, param3:Number) : void
      {
         var _loc4_:Particle2D = Particle2D(param2);
         var _loc5_:Number = 1 - this._drag * param3 / _loc4_.mass;
         if(_loc5_ < 0)
         {
            _loc4_.velX = 0;
            _loc4_.velY = 0;
         }
         else
         {
            _loc4_.velX *= _loc5_;
            _loc4_.velY *= _loc5_;
         }
      }
   }
}

