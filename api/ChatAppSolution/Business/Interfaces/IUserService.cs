using Domain.Entities;
using DTOs.User;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace Business.Interfaces
{
    public interface IUserService
    {
        // Create
        Task<User> CreateUserAsync(UserDto userDto);

        // Read
        Task<User?> GetUserByUsernameAsync(string username);
        Task<User> GetUserByUsernameForLogin(string username);
        Task<List<User>> GetAllUsersAsync();
        Task<User?> GetUserByIdAsync(int userId);
        Task<User> GetByIdAsync(int userId);

        // Update
        Task UpdateFcmTokenAsync(int userId, string fcmToken);

        // Online/offline
        Task UpdateOnlineStatusAsync(int userId, bool isOnline);
        Task SetConnectionIdAsync(int userId, string connectionId);

        // Helper
        Task<User?> GetUserByConnectionId(string connectionId);
        Task<List<User>> GetOnlineUsersAsync();

        // Logout
        Task Logout(int userId);
    }
}
