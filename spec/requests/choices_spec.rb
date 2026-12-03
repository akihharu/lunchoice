require 'rails_helper'

RSpec.describe "Choices", type: :request do
  describe "POST /choices" do
    it "ログインユーザーが選択した料理を記録できること" do
      user = create(:user)
      dish = create(:dish, name: "カツ丼",
                          cuisine: "和食", main_dish: "米")

      sign_in user

      expect {
        post choices_path, params: { dish_id: dish.id }
      }.to change { user.choices.where(dish: dish).count }.by(1)

      expect(response).to redirect_to(choices_path)
    end
  end
end