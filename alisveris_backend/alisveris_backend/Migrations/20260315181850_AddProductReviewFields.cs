using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace alisveris_backend.Migrations
{
    /// <inheritdoc />
    public partial class AddProductReviewFields : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<int>(
                name: "BuyerId",
                table: "Products",
                type: "int",
                nullable: true);

            migrationBuilder.AddColumn<byte>(
                name: "Rating",
                table: "Products",
                type: "tinyint",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "ReviewComment",
                table: "Products",
                type: "nvarchar(max)",
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "BuyerId",
                table: "Products");

            migrationBuilder.DropColumn(
                name: "Rating",
                table: "Products");

            migrationBuilder.DropColumn(
                name: "ReviewComment",
                table: "Products");
        }
    }
}
