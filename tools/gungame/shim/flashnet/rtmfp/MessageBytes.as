package flashnet.rtmfp
{
   import flash.utils.ByteArray;
   import flash.utils.Dictionary;
   import flash.utils.Endian;
   import flash.utils.IExternalizable;
   import flash.utils.getDefinitionByName;
   import flash.utils.getQualifiedClassName;

   /**
    * Serializer for NetStream.send() payloads that honours IExternalizable.
    *
    * Gungame sends registerClassAlias'd IExternalizable objects (PlayerStats,
    * ChampionActionData, LevelDataRaw, ...). Ruffle's AMF ignores
    * writeExternal/readExternal and only copies public fields, so private
    * state (e.g. PlayerStats' 22 private vars) would be lost. This ByteArray
    * hands itself to writeExternal/readExternal, so nested writeObject() /
    * readObject() calls inside them come back here too. Both ends are this
    * shim, so the tagged format below only has to agree with itself:
    *
    *   0 undefined  1 null  2 false  3 true  4 int(i32)  5 Number(f64)
    *   6 String(u32 len + UTF-8)  7 Array(u32 dense, values, u32 n, n x key/value)
    *   8 Object(u32 n, n x key/value)  9 IExternalizable(String class, writeExternal)
    *  10 ByteArray(u32 len + bytes)  11 Date(f64)  12 reference(u32 index)
    *  13 anything else via the player's own AMF (u32 len + bytes)
    */
   public class MessageBytes extends ByteArray
   {
      private var _written:Dictionary;

      private var _writtenCount:uint = 0;

      private var _read:Array;

      public function MessageBytes()
      {
         super();
         this.endian = Endian.BIG_ENDIAN;
         this._written = new Dictionary();
         this._read = [];
      }

      override public function writeObject(object:*) : void
      {
         this.encode(object);
      }

      override public function readObject() : *
      {
         return this.decode();
      }

      private function encode(value:*) : void
      {
         if(value === undefined)
         {
            this.writeByte(0);
            return;
         }
         if(value === null)
         {
            this.writeByte(1);
            return;
         }
         if(value is Boolean)
         {
            this.writeByte(value ? 3 : 2);
            return;
         }
         if(value is int)
         {
            this.writeByte(4);
            this.writeInt(int(value));
            return;
         }
         if(value is Number)
         {
            this.writeByte(5);
            this.writeDouble(Number(value));
            return;
         }
         if(value is String)
         {
            this.writeByte(6);
            this.writeString(String(value));
            return;
         }
         if(this._written[value] !== undefined)
         {
            this.writeByte(12);
            this.writeUnsignedInt(uint(this._written[value]));
            return;
         }
         var key:String;
         var keys:Array;
         var i:int;
         if(value is ByteArray)
         {
            this.remember(value);
            var bytes:ByteArray = ByteArray(value);
            this.writeByte(10);
            this.writeUnsignedInt(bytes.length);
            if(bytes.length > 0)
            {
               this.writeBytes(bytes,0,bytes.length);
            }
            return;
         }
         if(value is Date)
         {
            this.remember(value);
            this.writeByte(11);
            this.writeDouble(Date(value).time);
            return;
         }
         if(value is Array)
         {
            this.remember(value);
            var array:Array = value as Array;
            this.writeByte(7);
            this.writeUnsignedInt(array.length);
            i = 0;
            while(i < array.length)
            {
               this.encode(array[i]);
               i++;
            }
            keys = [];
            for(key in array)
            {
               if(!isIndex(key,array.length))
               {
                  keys.push(key);
               }
            }
            this.writeUnsignedInt(keys.length);
            for each(key in keys)
            {
               this.writeString(key);
               this.encode(array[key]);
            }
            return;
         }
         if(value is IExternalizable)
         {
            this.remember(value);
            this.writeByte(9);
            this.writeString(getQualifiedClassName(value));
            IExternalizable(value).writeExternal(this);
            return;
         }
         if(getQualifiedClassName(value) == "Object")
         {
            this.remember(value);
            keys = [];
            for(key in value)
            {
               keys.push(key);
            }
            this.writeByte(8);
            this.writeUnsignedInt(keys.length);
            for each(key in keys)
            {
               this.writeString(key);
               this.encode(value[key]);
            }
            return;
         }
         this.remember(value);
         var native:ByteArray = new ByteArray();
         native.writeObject(value);
         this.writeByte(13);
         this.writeUnsignedInt(native.length);
         this.writeBytes(native,0,native.length);
      }

      private function decode() : *
      {
         var tag:int = this.readUnsignedByte();
         var length:uint;
         var count:uint;
         var i:uint;
         var key:String;
         switch(tag)
         {
            case 0:
               return undefined;
            case 1:
               return null;
            case 2:
               return false;
            case 3:
               return true;
            case 4:
               return this.readInt();
            case 5:
               return this.readDouble();
            case 6:
               return this.readString();
            case 7:
               var array:Array = [];
               this._read.push(array);
               length = this.readUnsignedInt();
               i = 0;
               while(i < length)
               {
                  array[i] = this.decode();
                  i++;
               }
               count = this.readUnsignedInt();
               i = 0;
               while(i < count)
               {
                  key = this.readString();
                  array[key] = this.decode();
                  i++;
               }
               return array;
            case 8:
               var object:Object = {};
               this._read.push(object);
               count = this.readUnsignedInt();
               i = 0;
               while(i < count)
               {
                  key = this.readString();
                  object[key] = this.decode();
                  i++;
               }
               return object;
            case 9:
               var type:Class = getDefinitionByName(this.readString()) as Class;
               var instance:IExternalizable = IExternalizable(new type());
               this._read.push(instance);
               instance.readExternal(this);
               return instance;
            case 10:
               var bytes:ByteArray = new ByteArray();
               this._read.push(bytes);
               length = this.readUnsignedInt();
               if(length > 0)
               {
                  this.readBytes(bytes,0,length);
               }
               bytes.position = 0;
               return bytes;
            case 11:
               var date:Date = new Date(this.readDouble());
               this._read.push(date);
               return date;
            case 12:
               return this._read[this.readUnsignedInt()];
            case 13:
               var native:ByteArray = new ByteArray();
               length = this.readUnsignedInt();
               this.readBytes(native,0,length);
               native.position = 0;
               var value:* = native.readObject();
               this._read.push(value);
               return value;
            default:
               throw new Error("flashnet: bad message tag " + tag);
         }
      }

      private function remember(value:*) : void
      {
         this._written[value] = this._writtenCount++;
      }

      private function writeString(value:String) : void
      {
         var bytes:ByteArray = new ByteArray();
         bytes.writeUTFBytes(value);
         this.writeUnsignedInt(bytes.length);
         if(bytes.length > 0)
         {
            this.writeBytes(bytes,0,bytes.length);
         }
      }

      private function readString() : String
      {
         var length:uint = this.readUnsignedInt();
         return length == 0 ? "" : this.readUTFBytes(length);
      }

      private static function isIndex(key:String, length:uint) : Boolean
      {
         var index:Number = Number(key);
         return String(uint(index)) == key && index < length;
      }
   }
}
