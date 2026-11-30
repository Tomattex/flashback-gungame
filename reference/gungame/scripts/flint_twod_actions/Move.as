// Readable reference copy - original obfuscated name: §_-DB§.§_-gA§
package flint_twod_actions
{
   import flint_twod_particles.Particle2D;
   import flint_common_particles.Particle;
   import flint_common_emitters.Emitter;
   import flint_common_actions.ActionBase;
   
   public class Move extends ActionBase
   {
      
      public function Move()
      {
         super();
         priority = -10;
      }
      
      override public function update(param1:Emitter, param2:Particle, param3:Number) : void
      {
         var _loc4_:Particle2D = Particle2D(param2);
         _loc4_.particlePrevX = _loc4_.x;
         _loc4_.particlePrevY = _loc4_.y;
         _loc4_.x += _loc4_.velX * param3;
         _loc4_.y += _loc4_.velY * param3;
      }
   }
}

