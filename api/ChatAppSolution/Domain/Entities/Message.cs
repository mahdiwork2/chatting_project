using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Domain.Entities
{
    public class Message
    {
        public int Id { get; set; }
        public int UserFromId { get; set; }
        public int UserToId { get; set; }
        public string Content { get; set; } = string.Empty;
        public DateTime DateSent { get; set; } = DateTime.UtcNow;

        public User UserFrom { get; set; } = null!;
        public User UserTo { get; set; } = null!;
    }
}
