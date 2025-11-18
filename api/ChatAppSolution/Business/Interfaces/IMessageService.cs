using Domain.Entities;
using DTOs.Message;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Business.Interfaces
{
    public interface IMessageService
    {
        Task<Message> SendMessageAsync(MessageDto messageDto);
        Task<List<Message>> GetAllMessageBetweenTwoUser(int user1Id, int user2Id);
    }
}
