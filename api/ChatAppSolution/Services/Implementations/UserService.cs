using Business.Interfaces;
using Context;
using Domain.Entities;
using DTOs.User;
using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace Services.Implementations
{
    public class UserService : IUserService
    {
        private readonly AppDbContext _context;

        public UserService(AppDbContext context)
        {
            _context = context;
        }

        // ------------------------
        // Create new user
        // ------------------------
        public async Task<User> CreateUserAsync(UserDto userDto)
        {
            if (await _context.Users.AnyAsync(u => u.Username == userDto.Username))
                throw new Exception("Username already exists.");

            var user = new User
            {
                Username = userDto.Username,
                Password = userDto.Password,
                Email = userDto.Email,
                FcmToken = userDto.FcmToken,
                LastLogin = DateTime.UtcNow,
                IsOnline = false
            };

            _context.Users.Add(user);
            await _context.SaveChangesAsync();
            return user;
        }

        // ------------------------
        // Get user by username
        // ------------------------
        public async Task<User?> GetUserByUsernameAsync(string username)
        {
            return await _context.Users.FirstOrDefaultAsync(u => u.Username == username);
        }

        public async Task<User> GetUserByUsernameForLogin(string username)
        {
            var user = await _context.Users.FirstOrDefaultAsync(u => u.Username == username);
            if (user == null) throw new Exception("User not found");
            return user;
        }

        // ------------------------
        // Get user by ID
        // ------------------------
        public async Task<User?> GetUserByIdAsync(int userId)
        {
            return await _context.Users.FindAsync(userId);
        }

        public async Task<User> GetByIdAsync(int userId)
        {
            var user = await _context.Users.FindAsync(userId);
            if (user == null) throw new Exception("User not found");
            return user;
        }

        // ------------------------
        // Get all users
        // ------------------------
        public async Task<List<User>> GetAllUsersAsync()
        {
            return await _context.Users.ToListAsync();
        }

        // ------------------------
        // Update FCM token
        // ------------------------
        public async Task UpdateFcmTokenAsync(int userId, string fcmToken)
        {
            var user = await _context.Users.FindAsync(userId);
            if (user == null) throw new Exception("User not found");

            user.FcmToken = fcmToken;
            await _context.SaveChangesAsync();
        }

        // ------------------------
        // Online/offline status
        // ------------------------
        public async Task UpdateOnlineStatusAsync(int userId, bool isOnline)
        {
            var user = await _context.Users.FindAsync(userId);
            if (user == null) return;

            user.IsOnline = isOnline;
            if (!isOnline) user.LastSeen = DateTime.UtcNow;

            await _context.SaveChangesAsync();
        }

        public async Task SetConnectionIdAsync(int userId, string connectionId)
        {
            var user = await _context.Users.FindAsync(userId);
            if (user == null) return;

            user.ConnectionId = connectionId;
            await _context.SaveChangesAsync();
        }

        public async Task<User?> GetUserByConnectionId(string connectionId)
        {
            return await _context.Users.FirstOrDefaultAsync(u => u.ConnectionId == connectionId);
        }

        public async Task<List<User>> GetOnlineUsersAsync()
        {
            return await _context.Users.Where(u => u.IsOnline).ToListAsync();
        }

        // ------------------------
        // Logout
        // ------------------------
        public async Task Logout(int userId)
        {
            var user = await _context.Users.FindAsync(userId);
            if (user == null) return;

            user.IsOnline = false;
            user.LastSeen = DateTime.UtcNow;
            user.ConnectionId = null;
            await _context.SaveChangesAsync();
        }
    }
}
