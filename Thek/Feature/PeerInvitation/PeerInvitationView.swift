//
//  PeerInvitationView.swift
//  Thek
//
//  Created by 이은지 on 5/27/26.
//

import SwiftUI

struct PeerInvitationView: View {
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var peerInvitationViewModel: PeerInvitationViewModel
    @State private var isMoveToARPlaying = false

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    private let playerRole: PlayerRole
    private let roomPlanModel: RoomPlanModel?
    private let scanWorldMapData: Data?

    init(
        playerRole: PlayerRole,
        roomPlanModel: RoomPlanModel? = nil,
        scanWorldMapData: Data? = nil
    ) {
        self.playerRole = playerRole
        self.roomPlanModel = roomPlanModel
        self.scanWorldMapData = scanWorldMapData

        // FIXME: - 더 고민 필요
        /// role을 이용해 PeerInvitationViewModel을 생성하고, 그 객체를 SwiftUI의 @StateObject가 관리하도록 설정하는 코드
        _peerInvitationViewModel = StateObject(
            wrappedValue: PeerInvitationViewModel(role: playerRole)
        )
    }

    var body: some View {
        GeometryReader { geometryReader in
            ZStack {
                Color.secondary100
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    peerCardListView(
                        cardWidth: geometryReader.size.width * (146.0 / 402.0),
                        cardHeight: geometryReader.size.width * (146.0 / 402.0) * (175.0 / 146.0)
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 15)
                    
                    Spacer()
                    
                    peerListView
                        .padding(.horizontal, 35)
                        .frame(height: geometryReader.size.height * (203.0 / 724.0))
                    
                    Spacer()
                    
                    bottomButton
                        .padding(.horizontal, 35)
                        .padding(.bottom, 16)
                }
            }
        }
        .onAppear {
            peerInvitationViewModel.startBrowsing()
        }
        .onDisappear {
            peerInvitationViewModel.disconnectIfNeededForLeavingRoom()
            peerInvitationViewModel.stopBrowsing()
        }
        .onChange(of: peerInvitationViewModel.shouldDismissRoom) { _, shouldDismissRoom in
            guard shouldDismissRoom else { return }

            dismiss()
        }
        .onChange(of: peerInvitationViewModel.toastMessage) { _, message in
            guard let message else { return }
            
            ToastManager.shared.show(message)
        }
        .navigationDestination(isPresented: Binding(
            get: { peerInvitationViewModel.isGameStarted },
            set: { _ in }
        )) {
            ARPlayingView(role: playerRole, roomPlanModel: roomPlanModel, scanWorldMapData: scanWorldMapData)
        }
    }
}

extension PeerInvitationView {
    @ViewBuilder
    private func peerCardListView(
        cardWidth: CGFloat,
        cardHeight: CGFloat
    ) -> some View {
        LazyVGrid(columns: columns, spacing: 20) {
            roomPeerCards(
                cardWidth: cardWidth,
                cardHeight: cardHeight
            )
        }
    }
    
    @ViewBuilder
    private func roomPeerCards(
        cardWidth: CGFloat,
        cardHeight: CGFloat
    ) -> some View {
        ForEach(0..<4, id: \.self) { index in
            if index < peerInvitationViewModel.roomPlayers.count {
                let player = peerInvitationViewModel.roomPlayers[index]

                peerCardView(
                    name: player.name,
                    state: player.state,
                    width: cardWidth,
                    height: cardHeight
                )
            } else {
                peerCardView(
                    name: "",
                    state: .empty,
                    width: cardWidth,
                    height: cardHeight
                )
            }
        }
    }

    private func peerCardView(
        name: String,
        state: PeerCardState,
        width: CGFloat,
        height: CGFloat
    ) -> some View {
        ZStack(alignment: .top) {
            VStack(alignment: .center, spacing: 0) {
                if state.isEmpty {
                    Text("참가 대기중...")
                        .momengleFont(.body1)
                        .foregroundStyle(.black)
                } else {
                    Image(.gameCharacter)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .overlay(
                            Circle()
                                .stroke(state.imageBorderColor, lineWidth: 5)
                        )
                        .padding(.bottom, 22)

                    Text(name)
                        .momengleFont(.body2)
                        .bold()
                        .foregroundStyle(.black)
                }
            }
            .frame(width: width, height: height)
            .pixelBorder(
                backgroundColor: state.backgroundColor,
                borderColor: state.borderColor,
                outerBorderColor: state.outerBorderColor,
                pixel: 4
            )

            if state.isHost {
                hostBadge
                    .offset(y: -13)
            }
        }
    }

    private var hostBadge: some View {
        Text("방장")
            .momengleFont(.h3)
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .pixelBorder(
                backgroundColor: .primary700,
                borderColor: .primary700,
                outerBorderColor: .primary900,
                pixel: 3
            )
    }
}

extension PeerInvitationView {
    private var peerListView: some View {
        ZStack(alignment: .top) {
            Rectangle()
                .foregroundStyle(.clear)
                .pixelBorder(
                    backgroundColor: .white,
                    borderColor: .secondary500,
                    outerBorderColor: .secondary700,
                    pixel: 3
                )
                .padding(.top, 16)

            if peerInvitationViewModel.peerItems.isEmpty {
                Text("주변 친구를 찾고 있어요...")
                    .momengleFont(.h3)
                    .foregroundStyle(.gray)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.top, 16)
            } else {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(
                            Array(peerInvitationViewModel.peerItems.enumerated()),
                            id: \.element.id
                        ) { index, peer in
                            PeerRowView(
                                name: peer.name,
                                isInvited: peer.isInvited
                            ) {
                                peerInvitationViewModel.invitePeer(peer)
                            }
                            .padding(.horizontal, 16)

                            if index != peerInvitationViewModel.peerItems.count - 1 {
                                dashedDivider
                            }
                        }
                    }
                    .padding(.top, 10)
                }
                .padding(.top, 16)
            }

            Text("친구 초대")
                .momengleFont(.h3)
                .foregroundStyle(.white)
                .frame(height: 32)
                .padding(.horizontal, 24)
                .pixelBorder(
                    backgroundColor: .secondary700,
                    borderColor: .secondary700,
                    outerBorderColor: .secondary900,
                    pixel: 3
                )
        }
    }
    
    private var dashedDivider: some View {
        Rectangle()
            .frame(height: 1)
            .foregroundStyle(.clear)
            .overlay {
                Rectangle()
                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [3]))
                    .foregroundStyle(.secondary600)
            }
            .padding(.horizontal, 8)
    }
    
    private struct PeerRowView: View {
        let name: String
        let isInvited: Bool
        let onInvite: () -> Void

        var body: some View {
            HStack(spacing: 0) {
                Text(name)
                    .momengleFont(.h3)
                    .foregroundStyle(.black)

                Spacer()

                Button("초대하기") {
                    onInvite()
                }
                .disabled(isInvited)
                .momengleFont(.h3)
                .foregroundStyle(.black)
                .frame(width: 98, height: 32)
                .pixelBorder(
                    backgroundColor: isInvited ? .gray500 : .primary300,
                    borderColor: isInvited ? .gray400 : .primary100,
                    outerBorderColor: isInvited ? .gray500 : .primary700,
                    pixel: 3
                )
            }
            .frame(height: 58)
        }
    }
}

extension PeerInvitationView {
    
    @ViewBuilder
    private var bottomButton: some View {
        if playerRole == .host {
            hostButton
        } else {
            guestReadyButton
        }
    }
    
    private var hostButton: some View {
        Button {
            guard peerInvitationViewModel.areAllGuestsReady else { return }

            peerInvitationViewModel.toggleGameStarted()
            isMoveToARPlaying = true
        } label: {
            ActionButton(
                title: "게임 시작",
                titleColor: .white,
                backgroundColor: peerInvitationViewModel.areAllGuestsReady ? .red200 : .gray500,
                innerBorderColor: peerInvitationViewModel.areAllGuestsReady ? .red100 : .gray400,
                outerBorderColor: peerInvitationViewModel.areAllGuestsReady ? .red200 : .gray500,
                pixelSize: 3
            )
        }
        .disabled(!peerInvitationViewModel.areAllGuestsReady)
        .navigationDestination(isPresented: $isMoveToARPlaying) {
            ARPlayingView(role: playerRole, roomPlanModel: roomPlanModel, scanWorldMapData: scanWorldMapData)
        }
    }

    private var guestReadyButton: some View {
        Button {
            peerInvitationViewModel.toggleReady()
        } label: {
            ActionButton(
                title: peerInvitationViewModel.isReady ? "준비 완료" : "준비 하기",
                titleColor: .white,
                backgroundColor: peerInvitationViewModel.isReady ? .gray500 : .red200,
                innerBorderColor: peerInvitationViewModel.isReady ? .gray400 : .red100,
                outerBorderColor: peerInvitationViewModel.isReady ? .gray500 : .red200,
                pixelSize: 3
            )
        }
    }
}

#Preview {
    PeerInvitationView(playerRole: .host)
}
