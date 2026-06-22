using alisveris_backend.Entities;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using alisveris_backend.Data;

namespace alisveris_backend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class UsersController : ControllerBase
    {
        private readonly AppDbContext _context;

        public UsersController(AppDbContext context)
        {
            _context = context;
        }

        [HttpPost("{id}/upload-profile-picture")]
        public async Task<IActionResult> UploadProfilePicture(int id, [FromBody] ProfilePictureDto dto)
        {
            var user = await _context.Users.FindAsync(id);
            if (user == null) return NotFound("Kullanıcı bulunamadı.");

            user.ProfilePictureUrl = dto.Base64Image;

            _context.Entry(user).State = EntityState.Modified;
            await _context.SaveChangesAsync();

            return Ok(new { message = "Profil fotoğrafı güncellendi!", profilePictureUrl = user.ProfilePictureUrl });
        }

        [HttpGet("{id}/profile")]
        public async Task<IActionResult> GetUserProfile(int id)
        {
            var user = await _context.Users
                .Include(u => u.Products)
                .FirstOrDefaultAsync(u => u.Id == id);

            if (user == null) return NotFound("Kullanıcı bulunamadı.");

            var ratedProducts = user.Products.Where(p => p.Rating.HasValue).ToList();
            double averageRating = ratedProducts.Any() ? ratedProducts.Average(p => p.Rating.Value) : 0;

            var profileData = new
            {
                Id = user.Id,
                FullName = $"{user.FirstName} {user.LastName}",
                Email = user.Email,
                ProfilePictureUrl = user.ProfilePictureUrl,
                AverageRating = Math.Round(averageRating, 1),
                ReviewCount = ratedProducts.Count,

                ActiveProducts = user.Products
                    .Where(p => p.Status == 1)
                    .Select(p => new { p.Id, p.Title, p.Price, p.ImageUrl, p.Condition })
                    .ToList(),

                SoldProducts = user.Products
                    .Where(p => p.Status == 0 && p.Rating.HasValue)
                    .Select(p => new { p.Id, p.Title, p.Rating, p.ReviewComment })
                    .ToList()
            };

            return Ok(profileData);
        }

        public class ProfilePictureDto { public string Base64Image { get; set; } = string.Empty; }
    }
}