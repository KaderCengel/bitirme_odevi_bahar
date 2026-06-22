using System;
using System.ComponentModel.DataAnnotations.Schema;

namespace alisveris_backend.Entities
{
    public class Message
    {
        public int Id { get; set; }

        public int SenderId { get; set; }

        public int ReceiverId { get; set; }

        public int? ProductId { get; set; }

        public string Content { get; set; } = string.Empty;

        public DateTime SentAt { get; set; } = DateTime.Now;
        public bool IsRead { get; set; } = false;
        public virtual User? Sender { get; set; }

        public virtual User? Receiver { get; set; }
    }
}