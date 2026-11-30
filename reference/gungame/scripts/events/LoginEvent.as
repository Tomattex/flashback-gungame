// Readable reference copy - original obfuscated name: events.§_-Kt§
package events
{
   import flash.events.Event;
   
   public class LoginEvent extends Event
   {
      
      public static const LOGIN_PRESSED:String = "loginPressed";
      
      public static const GUEST_PRESSED:String = "guestPressed";
      
      public static const REGISTER_PRESSED:String = "registerPressed";
      
      public var username:String;
      
      public var password:String;
      
      public var guestName:String;
      
      public var remember:Boolean;
      
      public var email:String;
      
      public function LoginEvent(param1:String, param2:String = "", param3:String = "", param4:String = "", param5:String = "", param6:Boolean = false, param7:Boolean = false, param8:Boolean = false)
      {
         super(param1,param7,param8);
         this.username = param2;
         this.password = param3;
         this.guestName = param4;
         this.remember = param6;
         this.email = param5;
      }
      
      override public function clone() : Event
      {
         return new LoginEvent(type,this.username,this.password,this.guestName,this.email,this.remember,bubbles,cancelable);
      }
   }
}

