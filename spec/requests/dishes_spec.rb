require 'rails_helper'

RSpec.describe "Dishes", type: :request do
  describe "GET /dishes" do
    it "大カテゴリと主食の両方に一致する料理が表示されること" do
      matching_dish = create(:dish, name: "テスト用カツ丼",
                            cuisine: "和食", staple_food: "米")

      different_cuisine_dish = create(:dish, name: "テスト用オムライス",
                                      cuisine: "洋食", staple_food: "米")

      different_staple_food = create(:dish, name: "テスト用うどん",
                                   cuisine: "和食", staple_food: "麺")

      get dishes_path, params: { cuisine: "和食", staple_food: "米" }

      expect(response).to have_http_status(:success)
      expect(response.body).to include(matching_dish.name)
      expect(response.body).not_to include(different_cuisine_dish.name)
      expect(response.body).not_to include(different_staple_food.name)
    end
  end
end