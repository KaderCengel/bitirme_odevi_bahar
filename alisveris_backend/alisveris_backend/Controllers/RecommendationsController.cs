using Microsoft.AspNetCore.Mvc;
using System.Net.Http;
using System.Threading.Tasks;
using Newtonsoft.Json;
using alisveris_backend.Data;
using Microsoft.EntityFrameworkCore;

[Route("api/[controller]")]
[ApiController]
public class RecommendationsController : ControllerBase
{
    private readonly AppDbContext _context; 

    public RecommendationsController(AppDbContext context)
    {
        _context = context;
    }

    [HttpGet("{userId}")]
    public async Task<IActionResult> GetUserRecommendations(int userId)
    {
        using (HttpClient client = new HttpClient())
        {
            string pythonApiUrl = $"http://127.0.0.1:8000/recommend/{userId}";
            var response = await client.GetAsync(pythonApiUrl);

            if (!response.IsSuccessStatusCode)
            {
                return BadRequest("Yapay zeka servisine ulaşılamadı.");
            }

            var jsonString = await response.Content.ReadAsStringAsync();
            var result = JsonConvert.DeserializeObject<RecommendationResult>(jsonString);

            if (result == null || result.onerilen_urun_idleri == null)
            {
                return BadRequest($"Yapay Zeka Servisi Hata Döndürdü: {jsonString}");
            }

            var products = _context.Products
                .Include(p => p.User) 
                .Where(p => result.onerilen_urun_idleri.Contains(p.Id))
                .ToList();

            var orderedFeed = result.onerilen_urun_idleri
                .Select(id => products.FirstOrDefault(p => p.Id == id))
                .Where(p => p != null)
                .ToList();

            return Ok(orderedFeed);
        }
    }

    public class RecommendationResult
    {
        public int kullanici_id { get; set; }
        public List<int> onerilen_urun_idleri { get; set; }
        public string mesaj { get; set; }
        public string hata { get; set; }
    }
}