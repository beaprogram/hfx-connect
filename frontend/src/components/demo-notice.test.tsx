import { render, screen } from "@testing-library/react";
import { DemoNotice } from "./demo-notice";

describe("DemoNotice", () => {
  it("says the listings are invented when the demo flag is on", () => {
    render(<DemoNotice enabled />);

    expect(screen.getByRole("note", { name: /demo notice/i })).toHaveTextContent(/not real services/i);
  });

  it("renders nothing on a normal deployment", () => {
    const { container } = render(<DemoNotice enabled={false} />);

    expect(container).toBeEmptyDOMElement();
  });
});
