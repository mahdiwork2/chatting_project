using Business.Interfaces;
using Microsoft.AspNetCore.SignalR;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace Services.Hubs
{
    public class ChatHub : Hub
    {
        private readonly IUserService _userService;
        private static readonly HashSet<int> OnlineUserIds = new();

        public ChatHub(IUserService userService)
        {
            _userService = userService;
        }

        public override async Task OnConnectedAsync()
        {
            var userIdStr = Context.GetHttpContext()?.Request.Query["userId"];
            if (!int.TryParse(userIdStr, out int userId)) return;

            await _userService.UpdateOnlineStatusAsync(userId, true);
            OnlineUserIds.Add(userId);

            // Notify all others
            await Clients.Others.SendAsync("UserStatusChanged", userId, true);

            // Send snapshot of online users to this new user
            var alreadyOnline = OnlineUserIds.Where(id => id != userId).ToList();
            await Clients.Caller.SendAsync("UserStatusSnapshot", alreadyOnline);

            await base.OnConnectedAsync();
        }

        public override async Task OnDisconnectedAsync(Exception exception)
        {
            var userIdStr = Context.GetHttpContext()?.Request.Query["userId"];
            if (!int.TryParse(userIdStr, out int userId)) return;

            await _userService.UpdateOnlineStatusAsync(userId, false);
            OnlineUserIds.Remove(userId);

            await Clients.All.SendAsync("UserStatusChanged", userId, false);

            await base.OnDisconnectedAsync(exception);
        }
    }
}
