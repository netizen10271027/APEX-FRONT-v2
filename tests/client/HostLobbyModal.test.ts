import { HostLobbyModal } from "../../src/client/HostLobbyModal";

describe("HostLobbyModal player limit", () => {
  it("sets a maximum of eight human players in the game config", async () => {
    const modal = Object.create(HostLobbyModal.prototype) as any;
    const dispatchEvent = vi.fn();
    modal.dispatchEvent = dispatchEvent;
    Object.defineProperty(modal, "disabledUnits", {
      value: [],
      writable: true,
      configurable: true,
    });

    await modal.putGameConfig();

    const updateEvent = dispatchEvent.mock.calls[0][0] as CustomEvent;
    expect(updateEvent.type).toBe("update-game-config");
    expect(updateEvent.detail.config.maxPlayers).toBe(8);
  });
});
