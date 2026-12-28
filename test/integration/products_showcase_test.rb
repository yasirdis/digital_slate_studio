require "test_helper"

class ProductsShowcaseTest < ActionDispatch::IntegrationTest
  test "homepage Our Solutions displays 4 concise 3D product cards with Learn More links" do
    get root_path
    assert_response :success

    assert_includes response.body, "Digital Visiting Cards"
    assert_includes response.body, "Create and share your professional identity digitally."
    assert_includes response.body, "Digital Product Pages"
    assert_includes response.body, "Showcase your products, images and prices through one shareable link."
    assert_includes response.body, "Restaurant Digital Menus"
    assert_includes response.body, "Let customers explore your menu with a simple QR scan."
    assert_includes response.body, "Custom Digital Solutions"
    assert_includes response.body, "Turn your business ideas into customized digital solutions."

    assert_includes response.body, product_path("digital-visiting-cards")
    assert_includes response.body, product_path("digital-product-pages")
    assert_includes response.body, product_path("restaurant-digital-menus")
    assert_includes response.body, product_path("custom-solutions")

    assert_includes response.body, "Request Customization"
    assert_not_includes response.body, "onclick="
  end

  test "dedicated product pages render full sections with honest pricing and SEO metadata" do
    expectations = {
      "digital-visiting-cards" => { name: "Digital Visiting Cards", price: "₹20/mo", status: "Available Now" },
      "digital-product-pages" => { name: "Digital Product Pages", price: "Coming Soon", status: "Coming Soon" },
      "restaurant-digital-menus" => { name: "Restaurant Digital Menus", price: "Coming Soon", status: "Coming Soon" },
      "custom-solutions" => { name: "Custom Digital Solutions", price: "Custom Scope", status: "Available by Enquiry" }
    }

    expectations.each do |slug, info|
      get product_path(slug)
      assert_response :success, "Expected #{slug} to render"
      assert_includes response.body, info[:name]
      assert_includes response.body, info[:price]
      assert_includes response.body, info[:status]
      assert_includes response.body, "Product Overview"
      assert_includes response.body, "Key Features"
      assert_includes response.body, "Benefits"
      assert_includes response.body, "Use Cases"
      assert_includes response.body, "How It Works"
      assert_includes response.body, "Product Preview"
      assert_includes response.body, "Pricing &amp; Availability"
      assert_includes response.body, "Customization &amp; Contact"
      assert_includes response.body, "Common Questions"
      assert_includes response.body, %(<meta name="description")
      assert_not_includes response.body, "onclick="

      if slug == "digital-visiting-cards"
        assert_includes response.body, "data-vc-cinema"
        assert_includes response.body, "DigitalSlate QR"
        assert_includes response.body, "Contact Saved"
        assert_includes response.body, "Aarav Mehta"
        assert_includes response.body, "Founder &amp; Product Lead"
      else
        assert_not_includes response.body, "data-vc-cinema"
      end
    end
  end

  test "unknown product slug returns 404" do
    get product_path("does-not-exist")
    assert_response :not_found
  end

  test "enquiry form redirects safely back to known product page and rejects unknown slugs" do
    assert_difference -> { Enquiry.count }, 1 do
      post enquiries_path, params: {
        product_slug: "restaurant-digital-menus",
        enquiry: {
          enquiry_type: "feature_request",
          name: "Cafe Owner",
          contact_info: "cafe@example.com",
          subject: "Enquiry: Restaurant Digital Menus",
          message: "Looking for early access for a 20-item cafe menu."
        }
      }
    end
    assert_redirected_to product_path("restaurant-digital-menus", anchor: "request-customization")

    post enquiries_path, params: {
      product_slug: "https://evil.example/phish",
      enquiry: {
        enquiry_type: "custom_solution",
        name: "Safe User",
        contact_info: "safe@example.com",
        message: "Testing safe fallback redirect handling."
      }
    }
    assert_redirected_to root_path(anchor: "custom-solutions")
  end
end
