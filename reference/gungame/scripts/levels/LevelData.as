// Readable reference copy - original obfuscated name: §_-Xl§.§_-If§
package levels
{
   public class LevelData
   {
      
      protected var _brickArray:Array;
      
      protected var _gravity:Number;
      
      protected var _tilesetName:String;
      
      protected var _tilesetNumber:Number;
      
      protected var _brickSize:Number;
      
      protected var _minimalBrickList:Array;
      
      protected var _minimalSceneryList:Array;
      
      protected var _minimalSignpostList:Array;
      
      protected var _minimalSpawnpointList:Array;
      
      protected var _minimalMediumList:Array;
      
      protected var _levelWidth:Number;
      
      protected var _levelHeight:Number;
      
      protected var _flagBaseLocationArray:Array = new Array();
      
      protected var _flagLocationArray:Array = new Array();
      
      public var blockBaseBrightness:Number = 0.5;
      
      public var sceneryBrightness:Number = 0.9;
      
      public var backgroundBrightness:Number = 0;
      
      public var lightingID:Number = 0;
      
      private var _rawLevelData:LevelDataRaw;
      
      public var cornerTolerance:Number = 9;
      
      public function LevelData(param1:LevelDataRaw)
      {
         super();
         this.rawLevelData = param1;
      }
      
      public function get rawLevelData() : LevelDataRaw
      {
         return this._rawLevelData;
      }
      
      public function set rawLevelData(param1:LevelDataRaw) : *
      {
         this._gravity = param1.gravity;
         this._tilesetName = param1.tilesetName;
         this._tilesetNumber = param1.tilesetNumber;
         this._brickSize = param1.brickSize;
         this._minimalBrickList = param1.minimalBrickList;
         this._minimalSceneryList = param1.minimalSceneryList;
         this._minimalSignpostList = param1.minimalSignpostList;
         this._minimalSpawnpointList = param1.minimalSpawnpointList;
         this._flagBaseLocationArray = param1.flagBaseLocationArray;
         this._flagLocationArray = param1.flagLocationArray;
         this._minimalMediumList = param1.minimalMediumList;
         this.lightingID = param1.lightingID;
         if(this.lightingID == 0)
         {
            this.blockBaseBrightness = 0.5;
            this.sceneryBrightness = 0.9;
            this.backgroundBrightness = 0;
         }
         else if(this.lightingID == 1)
         {
            this.blockBaseBrightness = 0.35;
            this.sceneryBrightness = 0.75;
            this.backgroundBrightness = 0;
         }
         else if(this.lightingID == 2)
         {
            this.blockBaseBrightness = 0.2;
            this.sceneryBrightness = 0.5;
            this.backgroundBrightness = -50;
         }
         this._rawLevelData = param1;
         this.buildBrickArray();
      }
      
      public function get brickArray() : Array
      {
         return this._brickArray;
      }
      
      public function get gravity() : Number
      {
         return this._gravity;
      }
      
      public function get brickSize() : Number
      {
         return this._brickSize;
      }
      
      public function get levelWidth() : Number
      {
         return this._levelWidth;
      }
      
      public function set levelWidth(param1:Number) : *
      {
         this._levelWidth = param1;
      }
      
      public function get levelHeight() : Number
      {
         return this._levelHeight;
      }
      
      public function set levelHeight(param1:Number) : *
      {
         this._levelHeight = param1;
      }
      
      public function get tilesetName() : String
      {
         return this._tilesetName;
      }
      
      public function get tilesetNumber() : Number
      {
         return this._tilesetNumber;
      }
      
      public function set tilesetNumber(param1:Number) : *
      {
         this._tilesetNumber = param1;
      }
      
      public function get minimalBrickList() : Array
      {
         return this._minimalBrickList;
      }
      
      public function get minimalSceneryList() : Array
      {
         return this._minimalSceneryList;
      }
      
      public function get minimalSignpostList() : Array
      {
         return this._minimalSignpostList;
      }
      
      public function get minimalSpawnpointList() : Array
      {
         return this._minimalSpawnpointList;
      }
      
      public function get flagBaseLocationArray() : Array
      {
         return this._flagBaseLocationArray;
      }
      
      public function get flagLocationArray() : Array
      {
         return this._flagLocationArray;
      }
      
      public function get minimalMediumList() : Array
      {
         return this._minimalMediumList;
      }
      
      public function buildBrickArray() : *
      {
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         var _loc1_:Number = 0;
         var _loc2_:Number = 0;
         _loc3_ = 0;
         while(_loc3_ < this._minimalBrickList.length)
         {
            if(this._minimalBrickList[_loc3_].x > _loc1_)
            {
               _loc1_ = Number(this._minimalBrickList[_loc3_].x);
            }
            if(this._minimalBrickList[_loc3_].y > _loc2_)
            {
               _loc2_ = Number(this._minimalBrickList[_loc3_].y);
            }
            _loc3_++;
         }
         _loc4_ = 0;
         while(_loc4_ < this._minimalSceneryList.length)
         {
            if(this._minimalSceneryList[_loc4_].x > _loc1_)
            {
               _loc1_ = Number(this._minimalSceneryList[_loc4_].x);
            }
            if(this._minimalSceneryList[_loc4_].y > _loc2_)
            {
               _loc2_ = Number(this._minimalSceneryList[_loc4_].y);
            }
            _loc4_++;
         }
         var _loc5_:* = 0;
         while(_loc5_ < this._minimalMediumList.length)
         {
            if(this._minimalMediumList[_loc5_].x > _loc1_)
            {
               _loc1_ = Number(this._minimalMediumList[_loc5_].x);
            }
            if(this._minimalMediumList[_loc5_].y > _loc2_)
            {
               _loc2_ = Number(this._minimalMediumList[_loc5_].y);
            }
            _loc5_++;
         }
         this._levelWidth = _loc1_ + 1;
         this._levelHeight = _loc2_ + 1;
         this._brickArray = new Array(this._levelWidth);
         _loc3_ = 0;
         while(_loc3_ < this._brickArray.length)
         {
            this._brickArray[_loc3_] = new Array(this._levelHeight);
            _loc4_ = 0;
            while(_loc4_ < this._brickArray[_loc3_].length)
            {
               this._brickArray[_loc3_][_loc4_] = new LevelCell();
               _loc4_++;
            }
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < this._minimalBrickList.length)
         {
            this._brickArray[this._minimalBrickList[_loc3_].x][this._minimalBrickList[_loc3_].y].block = new LevelBlock(this._minimalBrickList[_loc3_].t,this._minimalBrickList[_loc3_].health);
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < this._minimalSceneryList.length)
         {
            this._brickArray[this._minimalSceneryList[_loc3_].x][this._minimalSceneryList[_loc3_].y].scenery = new LevelScenery(this._minimalSceneryList[_loc3_].t);
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < this._minimalMediumList.length)
         {
            this._brickArray[this._minimalMediumList[_loc3_].x][this._minimalMediumList[_loc3_].y].medium = new Medium(this._minimalMediumList[_loc3_].t);
            _loc3_++;
         }
      }
      
      public function isInsideLevel(param1:Number, param2:Number) : *
      {
         if(param1 >= 0 && param1 < this._levelWidth && param2 >= 0 && param2 < this._levelHeight)
         {
            return true;
         }
         return false;
      }
   }
}

