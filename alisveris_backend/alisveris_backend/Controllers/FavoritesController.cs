using alisveris_backend.Data;
using alisveris_backend.Entities;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using alisveris_backend.DTOs;

namespace alisveris_backend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class FavoritesController : ControllerBase
    {
        private readonly AppDbContext _context;

        public FavoritesController(AppDbContext context)
        {
            _context = context;
        }
        [HttpPost("toggle")]
        public async Task<IActionResult> ToggleFavorite([FromBody] FavoriteRequestDto request)
        {
            var product = await _context.Products.FindAsync(request.ProductId);
            if (product == null)
            {
                return NotFound("Ürün bulunamadı.");
            }

            var existingFavorite = await _context.Favorites
                .FirstOrDefaultAsync(f => f.UserId == request.UserId && f.ProductId == request.ProductId);

            if (existingFavorite != null)
            {
                _context.Favorites.Remove(existingFavorite);
                await _context.SaveChangesAsync();

                return Ok(new { isFavorite = false });
            }
            else
            {
                var newFavorite = new Favorite
                {
                    UserId = request.UserId,
                    ProductId = request.ProductId
                };
                _context.Favorites.Add(newFavorite);

                if (product.UserId != request.UserId)
                {
                    var notification = new Notification 
                    {
                        UserId = product.UserId, 
                        Title = "İlanınız Dikkat Çekiyor!",
                        Message = $"Bir kullanıcı '{product.Title}' adlı ilanınızı favorilerine ekledi.",
                        IsRead = false,
                        CreatedAt = DateTime.Now
                    };

                    _context.Notifications.Add(notification);
                }

                await _context.SaveChangesAsync();

                return Ok(new { isFavorite = true });
            }
        }
        [HttpGet("{userId}")]
        public async Task<IActionResult> GetUserFavorites(int userId)
        {
            var favoriteProducts = await _context.Favorites
                .Where(f => f.UserId == userId)
                .Include(f => f.Product) 
                .ThenInclude(p => p.User) 
                .Select(f => f.Product) 
                .ToListAsync();

            return Ok(favoriteProducts);
        }

        public class FavoriteRequest { public int UserId { get; set; } public int ProductId { get; set; } }
    }
}