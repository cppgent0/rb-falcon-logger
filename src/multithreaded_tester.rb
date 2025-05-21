# frozen_string_literal: true
# --------------------
class MultiThreadedTester
  # --------------------
  def initialize
    # this config takes about 2:10 minutes ro tun
    @log            = FalconLogger.new
    @num_threads    = 100
    @num_per_thread = 1000

    @finished          = false
    @queue             = Queue.new
    @background_thread = nil
    @child_threads     = []
  end

  # --------------------
  def _runner
    until @finished
      until @queue.empty?
        item = @queue.pop
        @log.line("_runner : item: #{item}")
        $stdout.flush
      end

      sleep(0.1) if @queue.empty? # wait for more
    end
  end

  # --------------------
  def run
    # Start a background thread
    _start_server

    @num_threads.times do |tid|
      @background_thread = Thread.new do
        @log.highlight('starting thread: ', tid)
        populate(tid)
      end
    end

    # wait for these to start
    sleep(0.100) until @child_threads.length == @num_threads
    @log.highlight('run: all child threads have started')

    @log.highlight('run: waiting for child threads to finish')
    sleep(0.100) until @child_threads.all?
    @log.highlight('run: all child threads have finished')

    term
    @log.highlight('run: done')
  end

  # --------------------
  def _start_server
    @background_thread = Thread.new do
      _runner
    end
    sleep(0.100)
  end

  # --------------------
  def populate(tid)
    @child_threads[tid] = false
    thread_id           = "T#{tid}"
    # Push items onto the queue from the main thread
    @num_per_thread.times do |i|
      # Push the item onto the queue. This will block if the queue is full.
      @queue.push([thread_id, i])
      @log.line("populate: pushed item: [#{thread_id},#{i}] onto the queue")

      # Don't overwhelm the system, sleep a bit
      # sleep(0.050)
      sleep(Random.rand(0.25))
    end
    @log.ok("populate: #{thread_id} done")
    @child_threads[tid] = true
  end

  # --------------------
  def term
    @log.highlight('term: entered')
    $stdout.flush

    @finished = true
    @log.highlight('run: waiting for background thread to complete.')
    @background_thread.join(2.0)

    until @queue.empty?
      @log.highlight("run: waiting for queue to empty... #{@queue.pop.length} items")
      sleep(0.100)
    end
  end
end
