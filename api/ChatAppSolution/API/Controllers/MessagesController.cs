using Business.Interfaces;
using DTOs.Message;
using Microsoft.AspNetCore.Mvc;
using Services.Implementations;

namespace API.Controllers
{

    [ApiController]
    [Route("api/[controller]")]
    public class MessagesController : ControllerBase
    {
        private readonly IMessageService _messageService;
        private readonly IUserService _userService;
        private readonly FirebaseService _firebaseService;


        public MessagesController(IMessageService messageService, IUserService userService,FirebaseService firebaseService)
        {
            _messageService = messageService;
            _userService = userService;
            _firebaseService = firebaseService;
        }
        [HttpPost("send")]
        public async Task<IActionResult> Send([FromBody] MessageDto messageDto)
        {
            try
            {

                // ✅ For testing: skip any authentication check
                // If you have authentication in production, remove/comment this line
                // messageDto.UserFromId = some authenticated user ID

                // 1️⃣ Save message
                var message = await _messageService.SendMessageAsync(messageDto);
                Console.WriteLine("Message saved successfully!");

                // 2️⃣ Get receiver info
                var receiver = await _userService.GetUserByIdAsync(message.UserToId);

                // 3️⃣ Send FCM notification if receiver has a token
                if (!string.IsNullOrEmpty(receiver.FcmToken))
                {
                    await _firebaseService.SendNotificationAsync(
                        receiver.FcmToken,
                        $"New message from user {message.UserFromId}",
                        message.Content
                    );
                    Console.WriteLine("Notification sent successfully!");
                }

                // 4️⃣ Return saved message
                return Ok(new
                {
                    message.Id,
                    message.UserFromId,
                    message.UserToId,
                    message.Content,
                    message.DateSent
                });
            }
            catch (Exception ex)
            {
                // Return detailed error for testing
                return BadRequest(new { message = ex.Message });
            }
        }
        [HttpPost("sendAll")]
        public async Task<IActionResult> SendAll([FromBody] ProdcastMessage prodcastMessage)
        {
            try
            {
                // 1️⃣ Get all users from DB
                var users = await _userService.GetAllUsersAsync();

                if (users == null || !users.Any())
                    return BadRequest(new { message = "No users found" });

                var notificationsSent = new List<int>();
                var notificationsSkipped = new List<int>();

                // 2️⃣ Loop through users
                foreach (var user in users)
                {
                    if (user.FcmToken == "")
                    {
                        continue;
                    }
                    // Skip the sender
                    if (user.Id == prodcastMessage.UserFromId)
                    {
                        notificationsSkipped.Add(user.Id);
                        continue;
                    }

                    // Create message for each user
                    var messageDto = new MessageDto
                    {
                        UserFromId = prodcastMessage.UserFromId,
                        UserToId = user.Id,
                        Content = prodcastMessage.Content
                    };

                    var message = await _messageService.SendMessageAsync(messageDto);

                    // Send notification only if FCM token exists
                    if (!string.IsNullOrEmpty(user.FcmToken))
                    {
                        try
                        {
                            await _firebaseService.SendNotificationAsync(
                                user.FcmToken,
                                $"New message from user {message.UserFromId}",
                                message.Content
                            );
                            notificationsSent.Add(user.Id);
                        }
                        catch (Exception ex)
                        {
                            notificationsSkipped.Add(user.Id);
                            Console.WriteLine($"⚠️ Could not send notification to user {user.Id}: {ex.Message}");
                        }
                    }
                    else
                    {
                        notificationsSkipped.Add(user.Id);
                        Console.WriteLine($"⚠️ User {user.Id} has no FCM token, notification skipped");
                    }
                }

                // 3️⃣ Return summary
                return Ok(new
                {
                    totalUsers = users.Count,
                    notificationsSentTo = notificationsSent,
                    notificationsSkipped = notificationsSkipped,
                    message = "Broadcast message sent to all users"
                });
            }
            catch (Exception ex)
            {
                return BadRequest(new { message = ex.Message });
            }
        }


        [HttpGet("{user1Id}/{user2Id}")]
        public async Task<IActionResult> GetMessageBetweenTwoUsers(int user1Id, int user2Id)
        {
            var messages = await _messageService.GetAllMessageBetweenTwoUser(user1Id, user2Id);
            if (messages == null || messages.Count == 0)
                return NotFound(new { message = "No messages found between these users." });

            return Ok(messages);
        }
    }

}
