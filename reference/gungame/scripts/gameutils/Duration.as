// Readable reference copy - original obfuscated name: §_-Zb§.§_-Rv§
package gameutils
{
   public class Duration
   {
      
      public static const MILLISECONDS_IN_YEAR:Number = 31556900000;
      
      public static const MILLISECONDS_IN_MONTH:Number = 2629740000;
      
      public static const MILLISECONDS_IN_DAY:Number = 86400000;
      
      public static const MILLISECONDS_IN_HOUR:Number = 3600000;
      
      public static const MILLISECONDS_IN_MINUTE:Number = 60000;
      
      public static const MILLISECONDS_IN_SECOND:Number = 1000;
      
      private var _totalMilliseconds:Number;
      
      public function Duration(param1:Number)
      {
         super();
         this._totalMilliseconds = Math.floor(param1);
      }
      
      public static function fromDates(param1:Date, param2:Date) : Duration
      {
         return new Duration(param2.time - param1.time);
      }
      
      public static function fromMilliseconds(param1:Number) : Duration
      {
         return new Duration(param1);
      }
      
      public static function fromSeconds(param1:Number) : Duration
      {
         return new Duration(param1 * MILLISECONDS_IN_SECOND);
      }
      
      public static function fromMinutes(param1:Number) : Duration
      {
         return new Duration(param1 * MILLISECONDS_IN_MINUTE);
      }
      
      public static function fromHours(param1:Number) : Duration
      {
         return new Duration(param1 * MILLISECONDS_IN_HOUR);
      }
      
      public static function fromDays(param1:Number) : Duration
      {
         return new Duration(param1 * MILLISECONDS_IN_DAY);
      }
      
      public static function stringToDate(param1:String) : Date
      {
         if(param1 == null)
         {
            return null;
         }
         if(param1.length != 10 && param1.length != 19)
         {
            return null;
         }
         param1 = param1.replace("-","/");
         param1 = param1.replace("-","/");
         return new Date(Date.parse(param1));
      }
      
      public function get days() : int
      {
         return int(this._totalMilliseconds / MILLISECONDS_IN_DAY);
      }
      
      public function get hours() : int
      {
         return int(this._totalMilliseconds / MILLISECONDS_IN_HOUR) % 24;
      }
      
      public function get minutes() : int
      {
         return int(this._totalMilliseconds / MILLISECONDS_IN_MINUTE) % 60;
      }
      
      public function get seconds() : int
      {
         return int(this._totalMilliseconds / MILLISECONDS_IN_SECOND) % 60;
      }
      
      public function get milliseconds() : int
      {
         return int(this._totalMilliseconds) % 1000;
      }
      
      public function get totalDays() : Number
      {
         return this._totalMilliseconds / MILLISECONDS_IN_DAY;
      }
      
      public function get totalHours() : Number
      {
         return this._totalMilliseconds / MILLISECONDS_IN_HOUR;
      }
      
      public function get totalMinutes() : Number
      {
         return this._totalMilliseconds / MILLISECONDS_IN_MINUTE;
      }
      
      public function get totalSeconds() : Number
      {
         return this._totalMilliseconds / MILLISECONDS_IN_SECOND;
      }
      
      public function get totalMilliseconds() : Number
      {
         return this._totalMilliseconds;
      }
      
      public function get readableDuration() : String
      {
         var _loc1_:Number = NaN;
         if(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_YEAR) > 1)
         {
            return String(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_YEAR)) + " years";
         }
         if(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_YEAR) > 0)
         {
            return String(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_YEAR)) + " year";
         }
         if(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_MONTH) > 1)
         {
            return String(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_MONTH)) + " months";
         }
         if(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_MONTH) > 0)
         {
            return String(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_MONTH)) + " month";
         }
         if(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_DAY) > 1)
         {
            return String(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_DAY)) + " days";
         }
         if(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_DAY) > 0)
         {
            return String(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_DAY)) + " day";
         }
         if(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_HOUR) > 1)
         {
            return String(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_HOUR)) + " hours";
         }
         if(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_HOUR) > 0)
         {
            return String(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_HOUR)) + " hour";
         }
         if(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_MINUTE) > 1)
         {
            return String(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_MINUTE)) + " minutes";
         }
         if(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_MINUTE) > 0)
         {
            return String(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_MINUTE)) + " minute";
         }
         if(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_SECOND) > 1)
         {
            return String(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_SECOND)) + " seconds";
         }
         if(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_SECOND) > 0)
         {
            return String(Math.floor(this._totalMilliseconds / MILLISECONDS_IN_SECOND)) + " second";
         }
         return "0 seconds";
      }
      
      public function add(param1:Date) : Date
      {
         var _loc2_:Date = new Date(param1.time);
         _loc2_.milliseconds += this.totalMilliseconds;
         return _loc2_;
      }
   }
}

