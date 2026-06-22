using System;
using System.ComponentModel.DataAnnotations.Schema;

namespace alisveris_backend.Entities
{
    public class Product
    {
        public int Id { get; set; }
        public string Title { get; set; } = string.Empty;
        public string Description { get; set; } = string.Empty;

        [Column(TypeName = "decimal(18,2)")]
        public decimal Price { get; set; }

        public byte Status { get; set; } = 1;

        public DateTime CreatedAt { get; set; } = DateTime.Now;

        public int UserId { get; set; }

        public User? User { get; set; }
        public string? Condition { get; set; }
        public string? Category { get; set; }
        public string? ImageUrl { get; set; }
        public int? BuyerId { get; set; } 
        public byte? Rating { get; set; } 
        public string? ReviewComment { get; set; } 
    }
}
