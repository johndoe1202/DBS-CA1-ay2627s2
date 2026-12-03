document.addEventListener("DOMContentLoaded", () => {
  // Check whether user is logged in
  const token = localStorage.getItem("token");

  if (!token) {
    window.location.href = "/auth/login";
    return;
  }

  // Display logged-in username
  const username = localStorage.getItem("username") || "User";
  const navUsername = document.getElementById("navUsername");

  if (navUsername) {
    navUsername.textContent = username;
  }

  // Retrieve form elements
  const form = document.getElementById("reviewForm");
  const message = document.getElementById("message");

  // Retrieve product ID from URL
  const params = new URLSearchParams(window.location.search);
  const productId = params.get("productId");

  if (productId) {
    document.getElementById("productId").value = productId;
  }

  // Submit review
  form.addEventListener("submit", async (event) => {
    event.preventDefault();

    const reviewData = {
      productId: Number(document.getElementById("productId").value),
      rating: Number(document.getElementById("rating").value),
      reviewText: document.getElementById("reviewText").value,
    };

    try {
      const response = await fetch("/api/review/create", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify(reviewData),
      });

      const data = await response.json();

      if (response.ok && data.success) {
        message.style.color = "green";
        message.textContent = data.message;

        document.getElementById("rating").value = "";
        document.getElementById("reviewText").value = "";
      } else {
        message.style.color = "red";
        message.textContent = data.message;
      }
    } catch (error) {
      console.error(error);
      message.style.color = "red";
      message.textContent = "Unable to create review.";
    }
  });
});
