// Readable reference copy - original obfuscated name: PlayerStats
package
{
   import emblems.EmblemData;
   import flash.net.registerClassAlias;
   import flash.utils.IDataInput;
   import flash.utils.IDataOutput;
   import flash.utils.IExternalizable;
   
   public class PlayerStats implements IExternalizable
   {
      
      private static const CLASS_ALIAS_REGISTERED:* = registerClassAlias("PlayerStats",PlayerStats);
      
      public static var XP_PER_LEVEL:Vector.<ProtectedNumber> = new <ProtectedNumber>[new ProtectedNumber(0),new ProtectedNumber(50),new ProtectedNumber(250),new ProtectedNumber(350),new ProtectedNumber(500),new ProtectedNumber(800),new ProtectedNumber(1200),new ProtectedNumber(1450),new ProtectedNumber(1550),new ProtectedNumber(1650),new ProtectedNumber(1750),new ProtectedNumber(1850),new ProtectedNumber(1950),new ProtectedNumber(2050),new ProtectedNumber(2150),new ProtectedNumber(2250),new ProtectedNumber(2350),new ProtectedNumber(2450),new ProtectedNumber(2550),new ProtectedNumber(2650),new ProtectedNumber(2700),new ProtectedNumber(2750),new ProtectedNumber(2800),new ProtectedNumber(2850),new ProtectedNumber(2900),new ProtectedNumber(2950),new ProtectedNumber(3000),new ProtectedNumber(3050),new ProtectedNumber(3100),new ProtectedNumber(4100),new ProtectedNumber(Infinity)];
      
      public static const PRIMARY_CURRENCY_PER_LEVEL:Number = 1;
      
      private var _level:ProtectedNumber = new ProtectedNumber(1);
      
      private var _xp:ProtectedNumber = new ProtectedNumber(0);
      
      private var _prestige:ProtectedNumber = new ProtectedNumber(0);
      
      private var _primaryCurrency:ProtectedNumber = new ProtectedNumber(0);
      
      private var _secondaryCurrency:ProtectedNumber = new ProtectedNumber(0);
      
      private var _currentSetup:ChampionGraphicData = new ChampionGraphicData();
      
      private var _userID:ProtectedNumber = new ProtectedNumber(-1);
      
      private var _minsPlayed:ProtectedNumber = new ProtectedNumber(0);
      
      private var _unlocks:PlayerUnlockData = new PlayerUnlockData();
      
      private var _currentSurvivalScore:ProtectedNumber = new ProtectedNumber(0);
      
      private var _energyIncome:ProtectedNumber = new ProtectedNumber(0);
      
      private var _energyBank:ProtectedNumber = new ProtectedNumber(0);
      
      private var _clanName:ProtectedString = new ProtectedString();
      
      private var _clanTag:ProtectedString = new ProtectedString();
      
      private var _clanID:ProtectedNumber = new ProtectedNumber();
      
      private var _totalXp:ProtectedNumber = new ProtectedNumber();
      
      private var _todaysMaxXp:ProtectedNumber = new ProtectedNumber(1500);
      
      private var _limitResetTime:ProtectedNumber = new ProtectedNumber(99999999999);
      
      private var _xpForClan:ProtectedNumber = new ProtectedNumber();
      
      private var _xpClanRatio:ProtectedNumber = new ProtectedNumber();
      
      private var _xpClanContribution:ProtectedNumber = new ProtectedNumber();
      
      public var emblemData:EmblemData;
      
      private var _clanEmblem:String = "";
      
      public function PlayerStats()
      {
         super();
      }
      
      public function get level() : Number
      {
         return this._level.real;
      }
      
      public function get xp() : Number
      {
         return this._xp.real;
      }
      
      public function get prestige() : Number
      {
         return this._prestige.real;
      }
      
      public function get primaryCurrency() : Number
      {
         return this._primaryCurrency.real;
      }
      
      public function get secondaryCurrency() : Number
      {
         return this._secondaryCurrency.real;
      }
      
      public function get currentSetup() : ChampionGraphicData
      {
         return this._currentSetup;
      }
      
      public function get userID() : Number
      {
         return this._userID.real;
      }
      
      public function get minsPlayed() : Number
      {
         return this._minsPlayed.real;
      }
      
      public function get unlocks() : PlayerUnlockData
      {
         return this._unlocks;
      }
      
      public function get currentSurvivalScore() : Number
      {
         return this._currentSurvivalScore.real;
      }
      
      public function get energyIncome() : Number
      {
         return this._energyIncome.real;
      }
      
      public function get energyBank() : Number
      {
         return this._energyBank.real;
      }
      
      public function get clanName() : String
      {
         return this._clanName.real;
      }
      
      public function get clanTag() : String
      {
         return this._clanTag.real;
      }
      
      public function get clanID() : Number
      {
         return this._clanID.real;
      }
      
      public function get totalXp() : Number
      {
         return this._totalXp.real;
      }
      
      public function get todaysMaxXp() : Number
      {
         return this._todaysMaxXp.real;
      }
      
      public function get limitResetTime() : Number
      {
         return this._limitResetTime.real;
      }
      
      public function get xpForClan() : Number
      {
         return this._xpForClan.real;
      }
      
      public function get xpClanRatio() : Number
      {
         return this._xpClanRatio.real;
      }
      
      public function get clanEmblem() : String
      {
         return this._clanEmblem;
      }
      
      public function get xpClanContribution() : Number
      {
         return this._xpClanContribution.real;
      }
      
      public function set level(param1:Number) : *
      {
         this._level.real = param1;
      }
      
      public function set xp(param1:Number) : *
      {
         this._xp.real = param1;
      }
      
      public function set prestige(param1:Number) : *
      {
         this._prestige.real = param1;
      }
      
      public function set primaryCurrency(param1:Number) : *
      {
         this._primaryCurrency.real = param1;
      }
      
      public function set secondaryCurrency(param1:Number) : *
      {
         this._secondaryCurrency.real = param1;
      }
      
      public function set userID(param1:Number) : *
      {
         this._userID.real = param1;
      }
      
      public function set minsPlayed(param1:Number) : *
      {
         this._minsPlayed.real = param1;
      }
      
      public function set currentSurvivalScore(param1:Number) : *
      {
         this._currentSurvivalScore.real = param1;
      }
      
      public function set energyIncome(param1:Number) : *
      {
         this._energyIncome.real = param1;
      }
      
      public function set energyBank(param1:Number) : *
      {
         this._energyBank.real = param1;
      }
      
      public function set clanName(param1:String) : *
      {
         this._clanName.real = param1;
      }
      
      public function set clanTag(param1:String) : *
      {
         this._clanTag.real = param1;
      }
      
      public function set clanID(param1:Number) : *
      {
         this._clanID.real = param1;
      }
      
      public function set totalXp(param1:Number) : *
      {
         this._totalXp.real = param1;
      }
      
      public function set todaysMaxXp(param1:Number) : *
      {
         this._todaysMaxXp.real = param1;
      }
      
      public function set limitResetTime(param1:Number) : *
      {
         this._limitResetTime.real = param1;
      }
      
      public function set xpClanRatio(param1:Number) : *
      {
         this._xpClanRatio.real = param1;
      }
      
      public function set xpForClan(param1:Number) : *
      {
         this._xpForClan.real = param1;
      }
      
      public function set clanEmblem(param1:String) : *
      {
         this._clanEmblem = param1;
         if(param1 != "")
         {
            this.emblemData = ChazTools.databaseStringToEmblemData(param1);
         }
      }
      
      public function set xpClanContribution(param1:Number) : *
      {
         this._xpClanContribution.real = param1;
      }
      
      public function increaseMinsPlayed(param1:Number) : *
      {
         this._minsPlayed.real += param1;
      }
      
      public function checkXPWithinDailyLimit(param1:Number) : Number
      {
         if(this._totalXp.real + param1 > this._todaysMaxXp.real)
         {
            param1 = this._todaysMaxXp.real - this._totalXp.real;
            this._totalXp.real = this._todaysMaxXp.real;
         }
         else
         {
            this._totalXp.real += param1;
         }
         return param1;
      }
      
      public function delegateXP(param1:Number) : *
      {
         var _loc2_:Number = Math.round((1 - this._xpClanRatio.real) * param1);
         var _loc3_:Number = Math.round(this._xpClanRatio.real * param1);
         this.addXP(_loc2_);
         this._xpForClan.real += _loc3_;
         this._xpClanContribution.real += _loc3_;
      }
      
      public function addXP(param1:Number) : *
      {
         var _loc2_:Number = NaN;
         if(this._xp.real + param1 >= XP_PER_LEVEL[this._level.real].real)
         {
            _loc2_ = this._xp.real + param1 - XP_PER_LEVEL[this._level.real].real;
            this._primaryCurrency.real += PRIMARY_CURRENCY_PER_LEVEL;
            ++this._level.real;
            this._xp.real = 0;
            GunGameMain.statTracker.trackLevelUp(this._level.real);
            this.addXP(_loc2_);
         }
         else
         {
            this._xp.real += param1;
         }
      }
      
      public function increaseSecondaryCurrency(param1:Number) : *
      {
         this._secondaryCurrency.real += param1;
      }
      
      public function readExternal(param1:IDataInput) : void
      {
         this._level.real = param1.readInt();
         this._xp.real = param1.readShort();
         this._prestige.real = param1.readShort();
         this._primaryCurrency.real = param1.readInt();
         this._secondaryCurrency.real = param1.readInt();
         this._currentSetup = param1.readObject();
         this._userID.real = param1.readInt();
         this._minsPlayed.real = param1.readInt();
         this._clanName.real = param1.readUTF();
         this._clanTag.real = param1.readUTF();
         this._clanID.real = param1.readShort();
         this.clanEmblem = param1.readUTF();
         if(this.clanEmblem != "")
         {
            this.emblemData = ChazTools.databaseStringToEmblemData(this.clanEmblem);
         }
      }
      
      public function writeExternal(param1:IDataOutput) : void
      {
         param1.writeInt(this._level.real);
         param1.writeShort(this._xp.real);
         param1.writeShort(this._prestige.real);
         param1.writeInt(this._primaryCurrency.real);
         param1.writeInt(this._secondaryCurrency.real);
         param1.writeObject(this._currentSetup);
         param1.writeInt(this._userID.real);
         param1.writeInt(this._minsPlayed.real);
         param1.writeUTF(this._clanName.real);
         param1.writeUTF(this._clanTag.real);
         param1.writeShort(this._clanID.real);
         param1.writeUTF(this.clanEmblem);
      }
   }
}

