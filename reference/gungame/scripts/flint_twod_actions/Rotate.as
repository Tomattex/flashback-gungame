// Readable reference copy - original obfuscated name: §_-DB§.§_-9u§
package flint_twod_actions
{
   import flint_twod_particles.Particle2D;
   import flint_common_particles.Particle;
   import flint_common_emitters.Emitter;
   import flint_common_actions.ActionBase;
   
   public class Rotate extends ActionBase
   {
      
      public function Rotate()
      {
         super();
         priority = -10;
      }
      
      override public function update(param1:Emitter, param2:Particle, param3:Number) : void
      {
         var _loc4_:Particle2D = Particle2D(param2);
         _loc4_.rotation += _loc4_.angVelocity * param3;
      }
   }
}

