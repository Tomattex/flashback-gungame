// Readable reference copy - original obfuscated name: §_-Xn§.Zone2D
package flint_twod_zones
{
   import flint_twod_particles.Particle2D;
   import flash.geom.Point;
   
   public interface Zone2D
   {
      
      function contains(param1:Number, param2:Number) : Boolean;
      
      function getLocation() : Point;
      
      function getArea() : Number;
      
      function collideParticle(param1:Particle2D, param2:Number = 1) : Boolean;
   }
}

