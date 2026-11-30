// Readable reference copy - original obfuscated name: ChampionGraphicData
package
{
   import flash.net.registerClassAlias;
   import flash.utils.IDataInput;
   import flash.utils.IDataOutput;
   import flash.utils.IExternalizable;
   
   public class ChampionGraphicData implements IExternalizable
   {
      
      private static const CLASS_ALIAS_REGISTERED:* = registerClassAlias("ChampionGraphicData",ChampionGraphicData);
      
      public var legsID:Number;
      
      public var torsoID:Number;
      
      public var otherID:Number;
      
      public var jetpackID:Number;
      
      public var headID:Number;
      
      public var legsHSL:Array;
      
      public var torsoHSL:Array;
      
      public var headHSL:Array;
      
      public function ChampionGraphicData()
      {
         super();
         this.legsID = 0;
         this.torsoID = 0;
         this.otherID = 0;
         this.jetpackID = 0;
         this.headID = 0;
         this.legsHSL = [0,0,0];
         this.torsoHSL = [0,0,0];
         this.headHSL = [0,0,0];
      }
      
      public function toString() : String
      {
         return String(this.legsID) + "," + String(this.torsoID) + "," + String(this.otherID) + "," + String(this.jetpackID) + "," + String(this.headID) + "," + String(this.legsHSL[0]) + "," + String(this.legsHSL[1]) + "," + String(this.legsHSL[2]) + "," + String(this.torsoHSL[0]) + "," + String(this.torsoHSL[1]) + "," + String(this.torsoHSL[2]) + "," + String(this.headHSL[0]) + "," + String(this.headHSL[1]) + "," + String(this.headHSL[2]);
      }
      
      public function fromString(param1:String) : *
      {
         var _loc2_:Array = null;
         if(param1)
         {
            _loc2_ = param1.split(",");
            this.legsID = _loc2_[0];
            this.torsoID = _loc2_[1];
            this.otherID = _loc2_[2];
            this.jetpackID = _loc2_[3];
            this.headID = _loc2_[4];
            this.legsHSL = [_loc2_[5],_loc2_[6],_loc2_[7]];
            this.torsoHSL = [_loc2_[8],_loc2_[9],_loc2_[10]];
            this.headHSL = [_loc2_[11],_loc2_[12],_loc2_[13]];
         }
      }
      
      public function writeExternal(param1:IDataOutput) : void
      {
         param1.writeInt(this.legsID);
         param1.writeInt(this.torsoID);
         param1.writeInt(this.otherID);
         param1.writeInt(this.jetpackID);
         param1.writeInt(this.headID);
         param1.writeInt(this.legsHSL[0]);
         param1.writeInt(this.legsHSL[1]);
         param1.writeInt(this.legsHSL[2]);
         param1.writeInt(this.torsoHSL[0]);
         param1.writeInt(this.torsoHSL[1]);
         param1.writeInt(this.torsoHSL[2]);
         param1.writeInt(this.headHSL[0]);
         param1.writeInt(this.headHSL[1]);
         param1.writeInt(this.headHSL[2]);
      }
      
      public function readExternal(param1:IDataInput) : void
      {
         this.legsID = param1.readInt();
         this.torsoID = param1.readInt();
         this.otherID = param1.readInt();
         this.jetpackID = param1.readInt();
         this.headID = param1.readInt();
         this.legsHSL[0] = param1.readInt();
         this.legsHSL[1] = param1.readInt();
         this.legsHSL[2] = param1.readInt();
         this.torsoHSL[0] = param1.readInt();
         this.torsoHSL[1] = param1.readInt();
         this.torsoHSL[2] = param1.readInt();
         this.headHSL[0] = param1.readInt();
         this.headHSL[1] = param1.readInt();
         this.headHSL[2] = param1.readInt();
      }
   }
}

