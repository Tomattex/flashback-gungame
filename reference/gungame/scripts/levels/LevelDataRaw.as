// Readable reference copy - original obfuscated name: §_-Xl§.LevelDataRaw
package levels
{
   import flash.geom.Point;
   import flash.net.registerClassAlias;
   import flash.utils.IDataInput;
   import flash.utils.IDataOutput;
   import flash.utils.IExternalizable;
   
   public class LevelDataRaw implements IExternalizable
   {
      
      private static const CLASS_ALIAS_REGISTERED:* = registerClassAlias("LevelDataRaw",LevelDataRaw);
      
      public var gravity:Number;
      
      public var tilesetName:String;
      
      public var tilesetNumber:int;
      
      public var brickSize:Number;
      
      public var minimalBrickList:Array;
      
      public var minimalSceneryList:Array;
      
      public var minimalSignpostList:Array;
      
      public var minimalSpawnpointList:Array;
      
      public var minimalMediumList:Array;
      
      public var flagBaseLocationArray:Array;
      
      public var flagLocationArray:Array;
      
      public var formatVersion:int;
      
      public var name:String = "";
      
      public var description:String = "";
      
      public var authorIDArray:Array = [];
      
      public var authorNameArray:Array = [];
      
      public var id:Number = 0;
      
      public var isPublicMap:Boolean = true;
      
      public var lightingID:Number = 0;
      
      public var pvp:Boolean = true;
      
      public var edit:Boolean = true;
      
      public var terrainDamage:Boolean = true;
      
      public var teams:Boolean = false;
      
      public var youtubeThemeID:String = "null";
      
      public function LevelDataRaw()
      {
         super();
      }
      
      public function readExternal(param1:IDataInput) : void
      {
         var _loc3_:* = undefined;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         this.formatVersion = param1.readShort();
         if(this.formatVersion >= 3)
         {
            this.name = param1.readUTF();
            this.description = param1.readUTF();
            _loc7_ = param1.readInt();
            this.authorIDArray = new Array();
            _loc3_ = 0;
            while(_loc3_ < _loc7_)
            {
               this.authorIDArray.push(param1.readUnsignedInt());
               _loc3_++;
            }
            _loc8_ = param1.readInt();
            this.authorNameArray = new Array();
            _loc3_ = 0;
            while(_loc3_ < _loc8_)
            {
               this.authorNameArray.push(param1.readUnsignedInt());
               _loc3_++;
            }
            this.id = param1.readUnsignedInt();
         }
         if(this.formatVersion >= 4)
         {
            this.isPublicMap = param1.readBoolean();
         }
         if(this.formatVersion >= 5)
         {
            this.lightingID = param1.readUnsignedInt();
         }
         this.gravity = param1.readFloat();
         this.tilesetName = param1.readUTF();
         this.tilesetNumber = param1.readInt();
         this.brickSize = param1.readFloat();
         var _loc2_:int = param1.readInt();
         this.minimalBrickList = new Array();
         _loc3_ = 0;
         while(_loc3_ < _loc2_)
         {
            this.minimalBrickList.push(param1.readObject());
            _loc3_++;
         }
         var _loc4_:int = param1.readInt();
         this.minimalSceneryList = new Array();
         _loc3_ = 0;
         while(_loc3_ < _loc4_)
         {
            this.minimalSceneryList.push(param1.readObject());
            _loc3_++;
         }
         var _loc5_:int = param1.readInt();
         this.minimalSignpostList = new Array();
         _loc3_ = 0;
         while(_loc3_ < _loc5_)
         {
            this.minimalSignpostList.push(param1.readObject());
            _loc3_++;
         }
         var _loc6_:int = param1.readInt();
         this.minimalSpawnpointList = new Array();
         _loc3_ = 0;
         while(_loc3_ < _loc6_)
         {
            this.minimalSpawnpointList.push(param1.readObject());
            _loc3_++;
         }
         this.flagBaseLocationArray = new Array();
         this.flagBaseLocationArray[1] = new Point();
         this.flagBaseLocationArray[1].x = param1.readInt();
         this.flagBaseLocationArray[1].y = param1.readInt();
         this.flagBaseLocationArray[2] = new Point();
         this.flagBaseLocationArray[2].x = param1.readInt();
         this.flagBaseLocationArray[2].y = param1.readInt();
         this.flagLocationArray = new Array();
         this.flagLocationArray[1] = new Point();
         this.flagLocationArray[1].x = param1.readInt();
         this.flagLocationArray[1].y = param1.readInt();
         this.flagLocationArray[2] = new Point();
         this.flagLocationArray[2].x = param1.readInt();
         this.flagLocationArray[2].y = param1.readInt();
         if(this.flagBaseLocationArray[1].x == -1 && this.flagBaseLocationArray[1].y == -1)
         {
            this.flagBaseLocationArray[1] = null;
         }
         if(this.flagBaseLocationArray[2].x == -1 && this.flagBaseLocationArray[2].y == -1)
         {
            this.flagBaseLocationArray[2] = null;
         }
         if(this.flagLocationArray[1].x == -1 && this.flagLocationArray[1].y == -1)
         {
            this.flagLocationArray[1] = null;
         }
         if(this.flagLocationArray[2].x == -1 && this.flagLocationArray[2].y == -1)
         {
            this.flagLocationArray[2] = null;
         }
         this.minimalMediumList = new Array();
         if(this.formatVersion >= 6)
         {
            _loc9_ = param1.readInt();
            _loc3_ = 0;
            while(_loc3_ < _loc9_)
            {
               this.minimalMediumList.push(param1.readObject());
               _loc3_++;
            }
         }
         if(this.formatVersion >= 7)
         {
            this.pvp = param1.readBoolean();
            this.edit = param1.readBoolean();
            this.terrainDamage = param1.readBoolean();
            this.teams = param1.readBoolean();
            this.youtubeThemeID = param1.readUTF();
         }
      }
      
      public function writeExternal(param1:IDataOutput) : void
      {
         var _loc3_:* = undefined;
         param1.writeShort(7);
         param1.writeUTF(this.name);
         param1.writeUTF(this.description);
         var _loc2_:int = int(this.authorIDArray.length);
         param1.writeInt(_loc2_);
         _loc3_ = 0;
         while(_loc3_ < _loc2_)
         {
            param1.writeUnsignedInt(this.authorIDArray[_loc3_]);
            _loc3_++;
         }
         var _loc4_:int = int(this.authorNameArray.length);
         param1.writeInt(_loc4_);
         _loc3_ = 0;
         while(_loc3_ < _loc4_)
         {
            param1.writeUnsignedInt(this.authorNameArray[_loc3_]);
            _loc3_++;
         }
         param1.writeUnsignedInt(this.id);
         param1.writeBoolean(this.isPublicMap);
         param1.writeUnsignedInt(uint(this.lightingID));
         param1.writeFloat(this.gravity);
         param1.writeUTF(this.tilesetName);
         param1.writeInt(this.tilesetNumber);
         param1.writeFloat(this.brickSize);
         var _loc5_:int = int(this.minimalBrickList.length);
         param1.writeInt(_loc5_);
         _loc3_ = 0;
         while(_loc3_ < _loc5_)
         {
            param1.writeObject(this.minimalBrickList[_loc3_]);
            _loc3_++;
         }
         var _loc6_:int = int(this.minimalSceneryList.length);
         param1.writeInt(_loc6_);
         _loc3_ = 0;
         while(_loc3_ < _loc6_)
         {
            param1.writeObject(this.minimalSceneryList[_loc3_]);
            _loc3_++;
         }
         var _loc7_:int = int(this.minimalSignpostList.length);
         param1.writeInt(_loc7_);
         _loc3_ = 0;
         while(_loc3_ < _loc7_)
         {
            param1.writeObject(this.minimalSignpostList[_loc3_]);
            _loc3_++;
         }
         var _loc8_:int = int(this.minimalSpawnpointList.length);
         param1.writeInt(_loc8_);
         _loc3_ = 0;
         while(_loc3_ < _loc8_)
         {
            param1.writeObject(this.minimalSpawnpointList[_loc3_]);
            _loc3_++;
         }
         if(this.flagBaseLocationArray[1])
         {
            param1.writeInt(this.flagBaseLocationArray[1].x);
            param1.writeInt(this.flagBaseLocationArray[1].y);
         }
         else
         {
            param1.writeInt(-1);
            param1.writeInt(-1);
         }
         if(this.flagBaseLocationArray[2])
         {
            param1.writeInt(this.flagBaseLocationArray[2].x);
            param1.writeInt(this.flagBaseLocationArray[2].y);
         }
         else
         {
            param1.writeInt(-1);
            param1.writeInt(-1);
         }
         if(this.flagLocationArray[1])
         {
            param1.writeInt(this.flagLocationArray[1].x);
            param1.writeInt(this.flagLocationArray[1].y);
         }
         else
         {
            param1.writeInt(-1);
            param1.writeInt(-1);
         }
         if(this.flagLocationArray[2])
         {
            param1.writeInt(this.flagLocationArray[2].x);
            param1.writeInt(this.flagLocationArray[2].y);
         }
         else
         {
            param1.writeInt(-1);
            param1.writeInt(-1);
         }
         var _loc9_:int = int(this.minimalMediumList.length);
         param1.writeInt(_loc9_);
         _loc3_ = 0;
         while(_loc3_ < _loc9_)
         {
            param1.writeObject(this.minimalMediumList[_loc3_]);
            _loc3_++;
         }
         param1.writeBoolean(this.pvp);
         param1.writeBoolean(this.edit);
         param1.writeBoolean(this.terrainDamage);
         param1.writeBoolean(this.teams);
         param1.writeUTF(this.youtubeThemeID);
      }
   }
}

