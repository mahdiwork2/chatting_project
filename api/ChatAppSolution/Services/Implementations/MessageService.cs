using Business.Interfaces;
using Context;
using Domain.Entities;
using DTOs.Message;
using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Services.Implementations
{
    public class MessageService : IMessageService
    {
        private readonly AppDbContext _context;

        public MessageService(AppDbContext context)
        {
            _context = context;
        }

        public async Task<Message> SendMessageAsync(MessageDto messageDto)
        {
            // Check if sender exists
            var sender = await _context.Users.FindAsync(messageDto.UserFromId);
            if (sender == null) throw new Exception("Sender not found");

            // Check if receiver exists
            var receiver = await _context.Users.FindAsync(messageDto.UserToId);
            if (receiver == null) throw new Exception("Receiver not found");

            var message = new Message
            {
                UserFromId = messageDto.UserFromId,
                UserToId = messageDto.UserToId,
                Content = messageDto.Content,
                DateSent = DateTime.Now,
            };

            _context.Messages.Add(message);
            await _context.SaveChangesAsync();

            return message;
        }

        public async Task<List<Message>> GetAllMessageBetweenTwoUser(int user1Id, int user2Id)
        {
            var query = _context.Messages
        .Where(m =>
            (m.UserFromId == user1Id && m.UserToId == user2Id) ||
            (m.UserFromId == user2Id && m.UserToId == user1Id));

            var messages = await query.ToListAsync();

            Console.WriteLine($"Found {messages.Count} messages between {user1Id} and {user2Id}");

            return messages;
        }

    }
}
