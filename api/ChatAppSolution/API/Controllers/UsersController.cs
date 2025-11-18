using Business.Interfaces;
using Domain.Entities;
using DTOs.User;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.SignalR;
using Services.Hubs;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace API.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class UsersController : ControllerBase
    {
        private readonly IUserService _userService;
        private readonly IHubContext<ChatHub> _hubContext;

        public UsersController(IUserService userService, IHubContext<ChatHub> hubContext)
        {
            _userService = userService;
            _hubContext = hubContext;
        }

        [HttpPost("register")]
        public async Task<IActionResult> Register([FromBody] UserDto userDto)
        {
            try
            {
                var user = await _userService.CreateUserAsync(userDto);
                return Ok(new
                {
                    user.Id,
                    user.Username,
                    user.Email,
                    user.LastLogin
                });
            }
            catch (Exception ex)
            {
                return BadRequest(new { message = ex.Message });
            }
        }

        [AllowAnonymous]
        [HttpPost("login")]
        public async Task<IActionResult> Login([FromBody] LoginRequest request)
        {
            var user = await _userService.GetUserByUsernameForLogin(request.Username);

            if (user == null || user.Password != request.Password)
                return BadRequest(new { message = "Invalid username or password" });

            // Update FCM token
            user.FcmToken = request.fcmToken;
            await _userService.UpdateFcmTokenAsync(user.Id, request.fcmToken);

            // Update online status
            await _userService.UpdateOnlineStatusAsync(user.Id, true);

            // Notify all clients
            await _hubContext.Clients.All.SendAsync("UserStatusChanged", user.Id, true);

            return Ok(new
            {
                user.Id,
                user.Username,
                user.Email,
                user.LastLogin,
                user.FcmToken,
                user.IsOnline
            });
        }

        [HttpGet("logout/{userId}")]
        public async Task<IActionResult> Logout(int userId)
        {
            await _userService.Logout(userId);
            await _hubContext.Clients.All.SendAsync("UserStatusChanged", userId, false);
            return Ok();
        }

        [HttpGet("all")]
        public async Task<IActionResult> GetAllUsers()
        {
            var users = await _userService.GetAllUsersAsync();
            var result = users.Select(u => new
            {
                u.Id,
                u.Username,
                u.Email,
                u.LastLogin,
                u.IsOnline
            }).ToList();

            return Ok(result);
        }

        [HttpGet("{id}")]
        public async Task<IActionResult> GetUser(int id)
        {
            var user = await _userService.GetByIdAsync(id);
            return Ok(user);
        }
    }
}
