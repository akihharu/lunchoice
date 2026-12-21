require 'rails_helper'

RSpec.describe Post, type: :model do
  let(:user) { create(:user) }
  let(:dish) { create(:dish) }

  it "ユーザー、料理、写真があれば有効であること" do
    post = build(:post, user: user, dish: dish)
    post.photo.attach(io: File.open(Rails.root.join('spec/fixtures/test_image.png')), filename: 'test.png', content_type: 'image/png')
    expect(post).to be_valid
  end

  it "写真がない場合は無効であること" do
    post = build(:post, user: user, dish: dish, photo: nil)
    post.valid?
    expect(post.errors[:photo]).to be_present
  end

  describe ".by_query" do
    it "料理名の一部が一致する投稿のみ取得できること" do
      curry_rice = create(:dish, name: "カレーライス",
                                  cuisine: "洋食", staple_food: "米")

      katsu_curry = create(:dish, name: "カツカレー",
                                   cuisine: "洋食", staple_food: "米")

      udon = create(:dish, name: "うどん",
                          cuisine: "和食", staple_food: "麺")

      matching_posts = [curry_rice, katsu_curry].map do |dish|
        post = build(:post, user: user, dish: dish)

        post.photo.attach(
          io: File.open(Rails.root.join("spec/fixtures/test_image.png")),
          filename: "test.png",
          content_type: "image/png"
        )

        post.save!
        post
      end

      non_matching_post = build(:post, user: user, dish: udon)

      non_matching_post.photo.attach(
        io: File.open(Rails.root.join("spec/fixtures/test_image.png")),
        filename: "test.png",
        content_type: "image/png"
      )

      non_matching_post.save!

      expect(Post.by_query("カレー")).to contain_exactly(*matching_posts)
    end
  end
end
