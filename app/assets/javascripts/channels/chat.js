// Live chat for rooms and direct messages.
//
// A chat page renders a thread element like:
//   <div class="thread" data-chat-channel="RoomChannel" data-chat-params='{"room_id":1}'>
// We subscribe to that channel and append each broadcast message to the thread.
(function () {
  var consumer = null;
  var subscription = null;

  function currentUserId() {
    var meta = document.querySelector('meta[name="current-user-id"]');
    return meta ? meta.content : null;
  }

  // Mark the viewer's own messages and show times in the viewer's time zone.
  function decorate(root) {
    var me = currentUserId();
    root.querySelectorAll('.msg').forEach(function (msg) {
      if (msg.dataset.authorId === me) msg.classList.add('mine');
    });
    root.querySelectorAll('time[data-local]').forEach(function (el) {
      var d = new Date(el.getAttribute('datetime'));
      var sameDay = d.toDateString() === new Date().toDateString();
      var time = d.toLocaleTimeString([], { hour: 'numeric', minute: '2-digit' });
      el.textContent = sameDay ? time : d.toLocaleDateString([], { month: 'short', day: 'numeric' }) + ', ' + time;
      el.removeAttribute('data-local');
    });
  }

  function scrollToBottom(el) {
    el.scrollTop = el.scrollHeight;
  }

  document.addEventListener('turbolinks:load', function () {
    decorate(document);

    if (subscription) {
      subscription.unsubscribe();
      subscription = null;
    }

    var thread = document.querySelector('[data-chat-channel]');
    if (!thread) return;
    scrollToBottom(thread);

    consumer = consumer || ActionCable.createConsumer();
    var params = JSON.parse(thread.dataset.chatParams || '{}');
    params.channel = thread.dataset.chatChannel;

    subscription = consumer.subscriptions.create(params, {
      received: function (data) {
        var empty = thread.querySelector('.thread-empty');
        if (empty) empty.remove();
        thread.insertAdjacentHTML('beforeend', data.html);
        decorate(thread);
        scrollToBottom(thread);
      }
    });

    var input = document.querySelector('.composer input[type="text"]');
    if (input) input.focus();
  });

  // After a message is posted over AJAX, clear the box; the message itself arrives over the socket.
  document.addEventListener('ajax:success', function (event) {
    var form = event.target;
    if (!form.classList.contains('composer')) return;
    form.reset();
    var input = form.querySelector('input[type="text"]');
    if (input) input.focus();
  });

  // Don't send empty messages.
  document.addEventListener('ajax:before', function (event) {
    var form = event.target;
    if (!form.classList || !form.classList.contains('composer')) return;
    var input = form.querySelector('input[type="text"]');
    if (input && !input.value.trim()) event.preventDefault();
  });
})();
