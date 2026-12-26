package m3render;

import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/** Background threads for the world scans; each scan owns one that lives as long as the game. */
final class Workers {
    private Workers() {
    }

    /** One daemon thread that runs its tasks in order. */
    static ExecutorService single(String name, int priority) {
        return Executors.newSingleThreadExecutor(task -> {
            Thread thread = new Thread(task, name);
            thread.setDaemon(true);
            thread.setPriority(priority);
            return thread;
        });
    }
}
