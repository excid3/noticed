require "test_helper"

class Noticed::NotificationTest < ActiveSupport::TestCase
  test "delegates params to event" do
    notification = noticed_notifications(:one)
    assert_equal notification.event.params, notification.params
  end

  test "delegates record to event" do
    notification = noticed_notifications(:one)
    assert_equal notification.event.record, notification.record
  end

  test "notification associations" do
    assert_equal 1, users(:one).notifications.count
  end

  test "read scope" do
    assert_equal 4, Noticed::Notification.read.count
  end

  test "unread scope" do
    assert_equal 0, Noticed::Notification.unread.count
  end

  test "seen scope" do
    assert_equal 4, Noticed::Notification.seen.count
  end

  test "unseen scope" do
    assert_equal 0, Noticed::Notification.unseen.count
  end

  test "mark_as_read" do
    Noticed::Notification.update_all(read_at: nil)
    assert_equal 0, Noticed::Notification.read.count
    Noticed::Notification.mark_as_read
    assert_equal 4, Noticed::Notification.read.count
    assert_equal 0, Noticed::Notification.mark_as_read
  end

  test "mark_as_unread" do
    Noticed::Notification.update_all(read_at: Time.current)
    assert_equal 4, Noticed::Notification.read.count
    Noticed::Notification.mark_as_unread
    assert_equal 0, Noticed::Notification.read.count
    assert_equal 0, Noticed::Notification.mark_as_unread
  end

  test "mark_as_seen" do
    Noticed::Notification.update_all(seen_at: nil)
    assert_equal 0, Noticed::Notification.seen.count
    Noticed::Notification.mark_as_seen
    assert_equal 4, Noticed::Notification.seen.count
    assert_equal 0, Noticed::Notification.mark_as_seen
  end

  test "mark_as_unseen" do
    Noticed::Notification.update_all(seen_at: Time.current)
    assert_equal 4, Noticed::Notification.seen.count
    Noticed::Notification.mark_as_unseen
    assert_equal 0, Noticed::Notification.seen.count
    assert_equal 0, Noticed::Notification.mark_as_unseen
  end

  test "mark_as_read_and_seen" do
    Noticed::Notification.update_all(read_at: nil, seen_at: nil)
    assert_equal 0, Noticed::Notification.read.count
    assert_equal 0, Noticed::Notification.seen.count
    Noticed::Notification.mark_as_read_and_seen
    assert_equal 4, Noticed::Notification.read.count
    assert_equal 4, Noticed::Notification.seen.count
    assert_equal 0, Noticed::Notification.mark_as_read_and_seen
  end

  test "mark_as_unread_and_unseen" do
    Noticed::Notification.update_all(read_at: Time.current, seen_at: Time.current)
    assert_equal 4, Noticed::Notification.read.count
    assert_equal 4, Noticed::Notification.seen.count
    Noticed::Notification.mark_as_unread_and_unseen
    assert_equal 0, Noticed::Notification.read.count
    assert_equal 0, Noticed::Notification.seen.count
    assert_equal 0, Noticed::Notification.mark_as_unread_and_unseen
  end

  test "mark_as_read_and_seen completes either missing timestamp within the scope" do
    one, two, three, four = noticed_notifications(:one, :two, :three, :four)
    one.update!(read_at: nil)
    two.update!(seen_at: nil)
    three.update!(read_at: nil, seen_at: nil)

    assert_no_changes -> { four.reload.updated_at } do
      Noticed::Notification.excluding(three).mark_as_read_and_seen
    end

    assert_predicate one.reload, :read?
    assert_predicate two.reload, :seen?
    assert_predicate three.reload, :unread?
    assert_predicate three, :unseen?
  end

  test "mark_as_unread_and_unseen clears either remaining timestamp" do
    one, two = noticed_notifications(:one, :two)
    one.update!(read_at: nil)
    two.update!(seen_at: nil)

    Noticed::Notification.mark_as_unread_and_unseen

    assert_predicate one.reload, :unseen?
    assert_predicate two.reload, :unread?
  end

  test "explicit timestamps apply even when already read" do
    time = 1.day.ago.change(usec: 0)
    users(:one).notifications.mark_as_read(read_at: time)

    assert_equal time, noticed_notifications(:one).read_at
  end

  test "a limit still selects the same notifications when some are already read" do
    second = Noticed::Notification.order(:id).second
    second.mark_as_unread!

    Noticed::Notification.order(:id).limit(1).mark_as_read

    assert_predicate second.reload, :unread?
  end

  test "read?" do
    assert noticed_notifications(:one).read?
  end

  test "unread?" do
    assert_not noticed_notifications(:one).unread?
  end

  test "seen?" do
    assert noticed_notifications(:one).seen?
  end

  test "unseen?" do
    assert_not noticed_notifications(:one).unseen?
  end

  test "notification url helpers" do
    assert_equal "http://localhost:3000/", CommentNotifier::Notification.new.root_url
  end

  test "ephemeral notification url helpers" do
    assert_equal "http://localhost:3000/", EphemeralNotifier::Notification.new.root_url
  end
end
