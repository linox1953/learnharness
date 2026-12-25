import { useEffect, useState } from "react";

/** Viewport below Tailwind's md boundary (768px). Post-mount only, so the
 *  server HTML and the first client render agree — no hydration mismatch. */
export function useIsMobile(): boolean {
	const [mobile, setMobile] = useState(false);
	useEffect(() => {
		if (typeof window.matchMedia !== "function") return;
		const mq = window.matchMedia("(max-width: 767px)");
		const sync = () => setMobile(mq.matches);
		sync();
		mq.addEventListener("change", sync);
		return () => mq.removeEventListener("change", sync);
	}, []);
	return mobile;
}