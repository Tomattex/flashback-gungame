// Readable reference copy - original obfuscated name: PlayerData
package
{
   import flash.net.registerClassAlias;
   import flash.utils.IDataInput;
   import flash.utils.IDataOutput;
   import flash.utils.IExternalizable;
   import flash.utils.getDefinitionByName;
   import flash.utils.getQualifiedClassName;
   
   public class PlayerData implements IExternalizable
   {
      
      private static const CLASS_ALIAS_REGISTERED:* = registerClassAlias("PlayerData",PlayerData);
      
      private var _userName:ProtectedString = new ProtectedString();
      
      private var _matchCurrency:ProtectedNumber = new ProtectedNumber();
      
      private var _team:ProtectedNumber = new ProtectedNumber();
      
      private var _canEdit:ProtectedNumber = new ProtectedNumber();
      
      private var _score:ProtectedNumber = new ProtectedNumber();
      
      private var _deaths:ProtectedNumber = new ProtectedNumber();
      
      private var _countryCode:String;
      
      public var ready:Boolean;
      
      public var peerID:String;
      
      public var ping:Number;
      
      public var playerInputs:PlayerInputs;
      
      public var weaponArray:Array;
      
      public var jetpack:Class;
      
      public var boots:Class;
      
      public var fps:Number;
      
      public var liveKey:String;
      
      public var machineKey:String;
      
      public var playerStats:PlayerStats;
      
      public function PlayerData()
      {
         super();
      }
      
      public function readExternal(param1:IDataInput) : void
      {
         this._userName.real = param1.readUTF();
         this.peerID = param1.readUTF();
         this.ping = param1.readFloat();
         this.playerInputs = param1.readObject();
         var _loc2_:int = param1.readInt();
         this.weaponArray = new Array();
         var _loc3_:* = 0;
         while(_loc3_ < _loc2_)
         {
            this.weaponArray[_loc3_] = getDefinitionByName(param1.readUTF()) as Class;
            _loc3_++;
         }
         this._matchCurrency.real = param1.readInt();
         this._team.real = param1.readShort();
         this.ready = param1.readBoolean();
         this.jetpack = getDefinitionByName(param1.readUTF()) as Class;
         this.boots = getDefinitionByName(param1.readUTF()) as Class;
         this.fps = param1.readFloat();
         this._canEdit.real = param1.readShort();
         this.playerStats = param1.readObject();
         this._score.real = param1.readInt();
         this._deaths.real = param1.readInt();
         this.liveKey = param1.readUTF();
         this.machineKey = param1.readUTF();
         this._countryCode = param1.readUTF();
      }
      
      public function writeExternal(param1:IDataOutput) : void
      {
         param1.writeUTF(this._userName.real);
         param1.writeUTF(this.peerID);
         param1.writeFloat(this.ping);
         param1.writeObject(this.playerInputs);
         param1.writeInt(this.weaponArray.length);
         var _loc2_:* = 0;
         while(_loc2_ < this.weaponArray.length)
         {
            param1.writeUTF(getQualifiedClassName(this.weaponArray[_loc2_]));
            _loc2_++;
         }
         param1.writeInt(this._matchCurrency.real);
         param1.writeShort(this._team.real);
         param1.writeBoolean(this.ready);
         param1.writeUTF(getQualifiedClassName(this.jetpack));
         param1.writeUTF(getQualifiedClassName(this.boots));
         param1.writeFloat(this.fps);
         param1.writeShort(this._canEdit.real);
         param1.writeObject(this.playerStats);
         param1.writeInt(this._score.real);
         param1.writeInt(this._deaths.real);
         param1.writeUTF(this.liveKey);
         param1.writeUTF(this.machineKey);
         param1.writeUTF(this._countryCode);
      }
      
      public function get score() : Number
      {
         return this._score.real;
      }
      
      public function set score(param1:Number) : *
      {
         this._score.real = param1;
      }
      
      public function get deaths() : Number
      {
         return this._deaths.real;
      }
      
      public function set deaths(param1:Number) : *
      {
         this._deaths.real = param1;
      }
      
      public function get userName() : String
      {
         return this._userName.real;
      }
      
      public function set userName(param1:String) : *
      {
         this._userName.real = param1;
      }
      
      public function get matchCurrency() : int
      {
         return int(this._matchCurrency.real);
      }
      
      public function set matchCurrency(param1:int) : *
      {
         this._matchCurrency.real = Number(param1);
      }
      
      public function get team() : Number
      {
         return this._team.real;
      }
      
      public function set team(param1:Number) : *
      {
         this._team.real = param1;
      }
      
      public function get canEdit() : int
      {
         return int(this._canEdit.real);
      }
      
      public function set canEdit(param1:int) : *
      {
         this._canEdit.real = Number(param1);
      }
      
      public function get countryCode() : String
      {
         return this._countryCode;
      }
      
      public function set countryCode(param1:String) : *
      {
         this._countryCode = param1;
      }
      
      public function get nameWithClanTag() : String
      {
         var _loc1_:String = "";
         if(this.playerStats.clanTag != "")
         {
            _loc1_ = this.playerStats.clanTag + " " + this._userName.real;
         }
         else
         {
            _loc1_ = this._userName.real;
         }
         return _loc1_;
      }
      
      public function get clanTag() : String
      {
         return this.playerStats.clanTag;
      }
   }
}

