using alisveris_backend.Data;
using alisveris_backend.Entities;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace alisveris_backend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class ProductsController : ControllerBase
    {
        private readonly AppDbContext _context;

        public ProductsController(AppDbContext context)
        {
            _context = context;
        }

        [HttpGet]
        public async Task<ActionResult<IEnumerable<Product>>> GetProducts()
        {
            var products = await _context.Products
                    .Include(p => p.User)
                    .Where(p => p.Status == 1)
                    .ToListAsync();

            return Ok(products);
        }

        [HttpPost]
        public async Task<IActionResult> CreateProduct(Product product)
        {
            _context.Products.Add(product);
            await _context.SaveChangesAsync();

            return Ok(product);
        }

        [HttpPost("{id}/buy")]
        public async Task<IActionResult> BuyProduct(int id, [FromBody] int buyerId)
        {
            var product = await _context.Products.FindAsync(id);

            if (product == null) return NotFound("İlan bulunamadı.");
            if (product.Status == 0) return BadRequest("Bu ürün maalesef az önce satıldı.");
            if (product.UserId == buyerId) return BadRequest("Kendi ilanınızı satın alamazsınız!");
            product.Status = 0;
            product.BuyerId = buyerId;

            var notification = new Notification
            {
                UserId = product.UserId, 
                Title = "Tebrikler, Ürününüz Satıldı!",
                Message = $"'{product.Title}' isimli ilanınız az önce satın alındı. Lütfen kargolama sürecini başlatın.",
                CreatedAt = DateTime.Now,
                IsRead = false
            };
            _context.Notifications.Add(notification);

            await _context.SaveChangesAsync();

            return Ok(new { message = "Satın alma işlemi başarıyla gerçekleşti!" });
        }

        public class ReviewDto { public int BuyerId { get; set; } public byte Rating { get; set; } public string Comment { get; set; } }

        [HttpPost("{id}/review")]
        public async Task<IActionResult> ReviewProduct(int id, [FromBody] ReviewDto review)
        {
            var product = await _context.Products.FindAsync(id);

            if (product == null) return NotFound("İlan bulunamadı.");
            if (product.BuyerId != review.BuyerId) return Unauthorized("Sadece bu ürünü satın alan kişi değerlendirme yapabilir!");
            if (product.Rating != null) return BadRequest("Bu ürün için zaten değerlendirme yapılmış.");

            product.Rating = review.Rating;
            product.ReviewComment = review.Comment;

            var notification = new Notification
            {
                UserId = product.UserId,
                Title = "Yeni Bir Değerlendirme Aldınız",
                Message = $"'{product.Title}' ürününüze {review.Rating} yıldız verildi.",
                CreatedAt = DateTime.Now,
                IsRead = false
            };
            _context.Notifications.Add(notification);

            await _context.SaveChangesAsync();

            return Ok(new { message = "Değerlendirmeniz başarıyla kaydedildi!" });
        }

        public class BulkBuyDto
        {
            public int BuyerId { get; set; }
            public List<int> ProductIds { get; set; } = new List<int>();
        }

        [HttpPost("buy-bulk")]
        public async Task<IActionResult> BuyBulkProducts([FromBody] BulkBuyDto request)
        {
            if (request.ProductIds == null || !request.ProductIds.Any())
                return BadRequest("Sepet boş.");

            var products = await _context.Products
                    .Where(p => request.ProductIds.Contains(p.Id))
                    .ToListAsync();

            if (products.Any(p => p.Status == 0))
                return BadRequest("Sepetinizdeki ürünlerden biri maalesef az önce satıldı!");

            if (products.Any(p => p.UserId == request.BuyerId))
                return BadRequest("Kendi ürünlerinizi satın alamazsınız.");

            foreach (var product in products)
            {
                product.Status = 0;
                product.BuyerId = request.BuyerId;
                var notification = new Notification
                {
                    UserId = product.UserId,
                    Title = "Tebrikler, Ürününüz Satıldı!",
                    Message = $"'{product.Title}' isimli ilanınız az önce satın alındı. Lütfen kargolama sürecini başlatın.",
                    CreatedAt = DateTime.Now,
                    IsRead = false
                };
                _context.Notifications.Add(notification);
            }

            await _context.SaveChangesAsync();

            return Ok(new { message = "Toplu satın alma işlemi başarıyla gerçekleşti!" });
        }

        [HttpGet("purchases/{buyerId}")]
        public async Task<ActionResult<IEnumerable<Product>>> GetPurchases(int buyerId)
        {
            var products = await _context.Products
              .Include(p => p.User)
                      .Where(p => p.BuyerId == buyerId)
              .ToListAsync();

            return Ok(products);
        }

        [HttpGet("sales/{sellerId}")]
        public async Task<ActionResult<IEnumerable<Product>>> GetSales(int sellerId)
        {
            var products = await _context.Products
              .Where(p => p.UserId == sellerId && p.Status == 0)
              .ToListAsync();

            return Ok(products);
        }

        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteProduct(int id)
        {
            var product = await _context.Products.FindAsync(id);

            if (product == null)
            {
                return NotFound("İlan bulunamadı.");
            }

            _context.Products.Remove(product);
            await _context.SaveChangesAsync();

            return Ok(new { message = "İlan başarıyla silindi." });
        }

        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateProduct(int id, [FromBody] Product updatedProduct)
        {
            var existingProduct = await _context.Products.FindAsync(id);

            if (existingProduct == null)
            {
                return NotFound("İlan bulunamadı.");
            }

            existingProduct.Title = updatedProduct.Title;
            existingProduct.Description = updatedProduct.Description;
            existingProduct.Price = updatedProduct.Price;
            existingProduct.Condition = updatedProduct.Condition;
            existingProduct.Category = updatedProduct.Category;

            _context.Entry(existingProduct).State = EntityState.Modified;
            await _context.SaveChangesAsync();

            return Ok(new { message = "İlan başarıyla güncellendi." });
        }
    }
}