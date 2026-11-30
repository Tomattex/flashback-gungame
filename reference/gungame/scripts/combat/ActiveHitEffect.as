// Readable reference copy - original obfuscated name: §_-KB§.§_-AZ§
package combat
{
   import flash.geom.Point;
   import flash.utils.*;
   
   public class ActiveHitEffect
   {
      
      private var affectedChampion:Champion;
      
      private var effectDefinition:ChampionHitEffectDefinition;
      
      private var _shooterID:Number;
      
      private var _shooterWeaponType:Class;
      
      private var _shooterTeam:Number;
      
      private var hasEffectEnded:Boolean = false;
      
      private var _vector:Point;
      
      private var ticksRemaining:Number;
      
      public function ActiveHitEffect(param1:Champion, param2:Number, param3:Class, param4:ChampionHitEffectDefinition, param5:Number = -1, param6:Point = null)
      {
         super();
         this.affectedChampion = param1;
         this._shooterID = param2;
         this._shooterWeaponType = param3;
         this._shooterTeam = param5;
         this.effectDefinition = param4;
         this.ticksRemaining = param4.effectLength;
         this._vector = param6;
      }
      
      public function apply() : *
      {
         if(this.effectDefinition.effectRelation == ChampionHitEffectDefinition.RELATION_ABSOLUTE)
         {
            this.affectedChampion[this.effectDefinition.effectName] -= this.effectDefinition.effectAmount;
         }
         else
         {
            this.affectedChampion[this.effectDefinition.effectName] = this.affectedChampion[this.effectDefinition.effectName] = this.affectedChampion[this.effectDefinition.effectName] * this.effectDefinition.effectAmount;
         }
         if(this.affectedChampion.health > this.affectedChampion.maxHealth)
         {
            this.affectedChampion.health = this.affectedChampion.maxHealth;
         }
         if(this._shooterID != -99 && this._shooterID != this.affectedChampion.championID)
         {
            this.affectedChampion.registerAttacker(this._shooterID);
         }
         --this.ticksRemaining;
         if(this.ticksRemaining <= 0)
         {
            this.hasEffectEnded = true;
         }
      }
      
      public function get effectName() : String
      {
         return this.effectDefinition.effectName;
      }
      
      public function get shooterID() : Number
      {
         return this._shooterID;
      }
      
      public function get shooterTeam() : Number
      {
         return this._shooterTeam;
      }
      
      public function get shooterWeaponType() : Class
      {
         return this._shooterWeaponType;
      }
      
      public function get expired() : Boolean
      {
         return this.hasEffectEnded;
      }
      
      public function get vector() : Point
      {
         return this._vector;
      }
   }
}

