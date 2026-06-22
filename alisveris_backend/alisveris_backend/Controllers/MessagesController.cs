using alisveris_backend.Data;
using alisveris_backend.Entities;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace alisveris_backend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class MessagesController : ControllerBase
    {
        private readonly AppDbContext _context;

        public MessagesController(AppDbContext context)
        {
            _context = context;
        }

        [HttpPost]
        public async Task<IActionResult> SendMessage([FromBody] Message message)
        {
            if (string.IsNullOrWhiteSpace(message.Content))
                return BadRequest("Mesaj içeriği boş olamaz.");

            message.SentAt = DateTime.Now;
            _context.Messages.Add(message);
            await _context.SaveChangesAsync();

            return Ok(new { success = true, message = "Mesaj gönderildi." });
        }

        [HttpGet("conversation")]
        public async Task<IActionResult> GetConversation([FromQuery] int user1Id, [FromQuery] int user2Id)
        {
            var messages = await _context.Messages
                .Where(m => (m.SenderId == user1Id && m.ReceiverId == user2Id) ||
                            (m.SenderId == user2Id && m.ReceiverId == user1Id))
                .OrderBy(m => m.SentAt)
                .ToListAsync();

            return Ok(messages);
        }
        [HttpGet("mychats/{userId}")]
        public async Task<IActionResult> GetMyChats(int userId)
        {
            var messages = await _context.Messages
                .Include(m => m.Sender)
                .Include(m => m.Receiver)
                .Where(m => m.SenderId == userId || m.ReceiverId == userId)
                .OrderByDescending(m => m.SentAt)
                .ToListAsync();

            var inbox = messages
                .GroupBy(m => m.SenderId == userId ? m.ReceiverId : m.SenderId)
                .Select(g => {
                    var lastMessage = g.First();
                    var otherUser = lastMessage.SenderId == userId ? lastMessage.Receiver : lastMessage.Sender;

                    return new
                    {
                        SohbetEdilenKullaniciId = otherUser.Id,
                        AdSoyad = $"{otherUser.FirstName} {otherUser.LastName}",
                        ProfilFotografi = otherUser.ProfilePictureUrl,
                        SonMesaj = lastMessage.Content,
                        Tarih = lastMessage.SentAt,
                        YeniMesajVarMi = lastMessage.SenderId != userId ? !lastMessage.IsRead : false
                    };
                })
                .ToList();

            return Ok(inbox);
        }

        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteMessage(int id)
        {
            var message = await _context.Messages.FindAsync(id);
            if (message == null)
                return NotFound("Mesaj bulunamadı.");

            _context.Messages.Remove(message);
            await _context.SaveChangesAsync();

            return Ok(new { success = true, message = "Mesaj başarıyla silindi." });
        }
      
        [HttpDelete("conversation")]
        public async Task<IActionResult> DeleteConversation([FromQuery] int user1Id, [FromQuery] int user2Id)
        {
            var messages = await _context.Messages
                .Where(m => (m.SenderId == user1Id && m.ReceiverId == user2Id) ||
                            (m.SenderId == user2Id && m.ReceiverId == user1Id))
                .ToListAsync();

            if (!messages.Any())
                return NotFound("Silinecek sohbet bulunamadı.");

            _context.Messages.RemoveRange(messages);
            await _context.SaveChangesAsync();

            return Ok(new { success = true, message = "Sohbet komple silindi." });
        }

        [HttpGet("unread-count/{userId}")]
        public async Task<IActionResult> GetUnreadCount(int userId)
        {
            var count = await _context.Messages
                .CountAsync(m => m.ReceiverId == userId && !m.IsRead);

            return Ok(new { unreadCount = count });
        }

        [HttpPost("mark-as-read/{senderId}/{receiverId}")]
        public async Task<IActionResult> MarkAsRead(int senderId, int receiverId)
        {
            var unreadMessages = await _context.Messages
                .Where(m => m.SenderId == senderId && m.ReceiverId == receiverId && !m.IsRead)
                .ToListAsync();

            if (unreadMessages.Any())
            {
                unreadMessages.ForEach(m => m.IsRead = true);
                await _context.SaveChangesAsync();
            }

            return Ok(new { success = true });
        }
    }
}