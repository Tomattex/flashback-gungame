// Readable reference copy - original obfuscated name: JukeBoxData
package
{
   import flash.net.registerClassAlias;
   import flash.utils.IDataInput;
   import flash.utils.IDataOutput;
   import flash.utils.IExternalizable;
   
   public class JukeBoxData implements IExternalizable
   {
      
      private static const CLASS_ALIAS_REGISTERED:* = registerClassAlias("JukeBoxData",JukeBoxData);
      
      public var videoTimeSeconds:Number;
      
      public var playVideoID:String;
      
      public var loop:Boolean;
      
      public var isVideoPlaying:Boolean;
      
      public function JukeBoxData()
      {
         super();
      }
      
      public function readExternal(param1:IDataInput) : void
      {
         this.videoTimeSeconds = param1.readUnsignedInt();
         this.playVideoID = param1.readUTF();
         this.loop = param1.readBoolean();
         this.isVideoPlaying = param1.readBoolean();
      }
      
      public function writeExternal(param1:IDataOutput) : void
      {
         param1.writeUnsignedInt(uint(this.videoTimeSeconds));
         param1.writeUTF(this.playVideoID);
         param1.writeBoolean(this.loop);
         param1.writeBoolean(this.isVideoPlaying);
      }
   }
}

