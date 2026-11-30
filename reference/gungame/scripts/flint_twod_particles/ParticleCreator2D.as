// Readable reference copy - original obfuscated name: §_-7U§.ParticleCreator2D
package flint_twod_particles
{
   import flint_common_particles.ParticleFactory;
   import flint_common_particles.Particle;
   import particlestats.ParticleCounter;
   
   public class ParticleCreator2D implements ParticleFactory
   {
      
      private var _particles:Vector.<Particle>;
      
      public function ParticleCreator2D()
      {
         super();
         this._particles = new Vector.<Particle>();
      }
      
      public function createParticle() : Particle
      {
         ++ParticleCounter.liveParticleCount;
         if(this._particles.length)
         {
            return this._particles.pop();
         }
         return new Particle2D();
      }
      
      public function disposeParticle(param1:Particle) : void
      {
         --ParticleCounter.liveParticleCount;
         if(param1 is Particle2D)
         {
            param1.initialize();
            this._particles.push(param1);
         }
      }
      
      public function clearAllParticles() : void
      {
         this._particles = new Vector.<Particle>();
      }
   }
}

