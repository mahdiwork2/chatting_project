using Domain.Entities;
using FirebaseAdmin;
using FirebaseAdmin.Messaging;
using Google.Apis.Auth.OAuth2;
using Microsoft.Identity.Client.Platforms.Features.DesktopOs.Kerberos;
using FirebaseMessage = FirebaseAdmin.Messaging.Message;
using FirebaseNotification = FirebaseAdmin.Messaging.Notification;


public class FirebaseService
{
    private readonly FirebaseMessaging _messaging;

    public FirebaseService()
    {
        if (FirebaseApp.DefaultInstance == null)
        {
            FirebaseApp.Create(new AppOptions()
            {
                Credential = GoogleCredential.FromFile("C:/secrets/chattingproject-2d0db-firebase-adminsdk-fbsvc-32925591d4.json")

            });
        }
        _messaging = FirebaseMessaging.DefaultInstance;
    }

    public async Task SendNotificationAsync(string fcmToken, string title, string body)
    {
        var message = new FirebaseAdmin.Messaging.Message()
        {
            Token = fcmToken,
            Notification = new FirebaseAdmin.Messaging.Notification()
            {
                Title = title,
                Body = body
            },
            Data = new Dictionary<string, string>
            {
                { "click_action", "FLUTTER_NOTIFICATION_CLICK" },
                { "type", "chat_message" }
            },
            Android = new AndroidConfig
            {
                Priority = Priority.High,
                Notification = new AndroidNotification
                {
                    Sound = "default",
                    ChannelId = "chat_messages"
                }
            },
            Apns = new ApnsConfig
            {
                Aps = new Aps
                {
                    Sound = "default",
                    ContentAvailable = true
                }
            }
        };

        await _messaging.SendAsync(message);
    }
}