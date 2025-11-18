using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace DTOs.Message
{
    public class ProdcastMessage
    {
        public int UserFromId { get; set; }
        public string Content { get; set; } = string.Empty;
    }
}
