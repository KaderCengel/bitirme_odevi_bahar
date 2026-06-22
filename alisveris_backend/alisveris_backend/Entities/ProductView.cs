namespace alisveris_backend.Entities
{
        public class ProductView
        {
            public int Id { get; set; }
            public int UserId { get; set; }
            public int ProductId { get; set; }
            public DateTime ViewedAt { get; set; } = DateTime.Now;
        }
}
