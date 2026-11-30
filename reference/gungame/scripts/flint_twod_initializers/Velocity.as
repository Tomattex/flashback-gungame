// Readable reference copy - original obfuscated name: §_-Zf§.§_-N4§
package flint_twod_initializers
{
   import flint_twod_particles.Particle2D;
   import flint_common_particles.Particle;
   import flint_common_emitters.Emitter;
   import flint_common_initializers.InitializerBase;
   import flint_twod_zones.Zone2D;
   import flash.geom.Point;
   
   public class Velocity extends InitializerBase
   {
      
      private var _zone:Zone2D;
      
      public function Velocity(param1:Zone2D = null)
      {
         super();
         this.zone = param1;
      }
      
      public function get zone() : Zone2D
      {
         return this._zone;
      }
      
      public function set zone(param1:Zone2D) : void
      {
         this._zone = param1;
      }
      
      override public function initialize(param1:Emitter, param2:Particle) : void
      {
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc3_:Particle2D = Particle2D(param2);
         var _loc4_:Point = this._zone.namespace1::getLocation();
         if(_loc3_.rotation == 0)
         {
            _loc3_.velX = _loc4_.x;
            _loc3_.velY = _loc4_.y;
         }
         else
         {
            _loc5_ = Math.sin(_loc3_.rotation);
            _loc6_ = Math.cos(_loc3_.rotation);
            _loc3_.velX = _loc6_ * _loc4_.x - _loc5_ * _loc4_.y;
            _loc3_.velY = _loc6_ * _loc4_.y + _loc5_ * _loc4_.x;
         }
      }
   }
}

namespace namespace1 = "org.flintparticles.twoD.zones:Zone2D";
