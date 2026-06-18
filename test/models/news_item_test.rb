require "test_helper"

class NewsItemTest < ActiveSupport::TestCase
  test "dedupe_key_for は同じURLの表記揺れを同一キーにする" do
    a = NewsItem.dedupe_key_for(url: "https://example.com/news/1?utm=x", title: "A")
    b = NewsItem.dedupe_key_for(url: "https://example.com/news/1/#frag", title: "B")
    assert_equal a, b, "クエリ/フラグメント/末尾スラッシュを無視して同一視する"
  end

  test "dedupe_key_for はURLが無ければタイトルから作る" do
    key = NewsItem.dedupe_key_for(url: nil, title: "見出しだけ")
    assert_equal NewsItem.dedupe_key_for(url: "", title: "見出しだけ"), key
    assert key.present?
  end

  test "異なる記事は異なるキーになる" do
    a = NewsItem.dedupe_key_for(url: "https://example.com/a", title: "A")
    b = NewsItem.dedupe_key_for(url: "https://example.com/b", title: "B")
    assert_not_equal a, b
  end
end
