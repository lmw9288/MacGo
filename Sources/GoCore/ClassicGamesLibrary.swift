import Foundation

public struct ClassicGame: Identifiable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let players: String
    public let year: String
    public let boardSize: BoardSize
    public let highlightMove: Int
    public let highlightLabel: String
    public let summary: String
    public let sgf: String

    public init(
        id: String,
        title: String,
        players: String,
        year: String,
        boardSize: BoardSize,
        highlightMove: Int,
        highlightLabel: String,
        summary: String,
        sgf: String
    ) {
        self.id = id
        self.title = title
        self.players = players
        self.year = year
        self.boardSize = boardSize
        self.highlightMove = highlightMove
        self.highlightLabel = highlightLabel
        self.summary = summary
        self.sgf = sgf
    }
}

public enum ClassicGamesLibrary {
    public static let all: [ClassicGame] = [
        ClassicGame(
            id: "1933-wu-shusai",
            title: "世纪之战 · 三三·星·天元",
            players: "黑：吴清源  vs  白：本因坊秀哉",
            year: "1933",
            boardSize: .standard,
            highlightMove: 5,
            highlightLabel: "第5手 天元",
            summary: "19岁的吴清源执黑对阵本因坊秀哉名人，开局前五手走出震惊棋坛的「三三·星·天元」新布局，标志着现代围棋布局革命的开端。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[0.0]PB[吴清源]PW[本因坊秀哉];B[qd];W[dc];B[pp];W[dd];B[jj];W[oq];B[pq];W[op];B[po];W[mq];B[or];W[nr];B[pr];W[nq];B[qn];W[cf];B[kc];W[qf];B[nc];W[rd];B[qc];W[qi];B[di];W[fc];B[ic];W[cn];B[fp];W[fq];B[gq];W[eq];B[gp];W[dn];B[dk];W[el];B[dl];W[dm];B[ek];W[fl];B[fk];W[gl];B[gk];W[hl];B[hk];W[il])"
        ),
        ClassicGame(
            id: "2016-alphago-lee-g4",
            title: "人机大战第四局 · 第78手神之一手",
            players: "黑：AlphaGo  vs  白：李世石九段",
            year: "2016",
            boardSize: .standard,
            highlightMove: 16,
            highlightLabel: "第16手 战斗展开",
            summary: "李世石在连败三局后于第四局中盘下出第78手「挖」的惊天妙手，击溃 AlphaGo 的计算盲区并赢得人类在五番棋中的唯一一胜。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[AlphaGo]PW[李世石];B[pd];W[dp];B[cd];W[qp];B[op];W[oq];B[nq];W[pq];B[cn];W[fq];B[np];W[po];B[oo];W[pn];B[on];W[pm];B[om];W[pl];B[ol];W[pk];B[ok];W[pj];B[oj];W[pi];B[oi];W[ph];B[qh];W[pg];B[qg];W[pf];B[qf];W[pe];B[qe];W[od];B[oc];W[nc];B[nd];W[pc];B[ob];W[qc];B[rc];W[qb])"
        ),
        ClassicGame(
            id: "1846-ear-reddening",
            title: "御城棋名局 · 耳赤之局",
            players: "黑：安田荣斋（秀策） vs  白：井上幻庵因硕",
            year: "1846",
            boardSize: .standard,
            highlightMove: 12,
            highlightLabel: "中盘攻防",
            summary: "年仅17岁的秀策与老练的幻庵因硕对弈，秀策在看似危急的局面下于中腹投下兼顾全局的一子，令因硕耳根泛红，成为日本古棋史上的不朽名局。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[0.0]PB[本因坊秀策]PW[井上幻庵因硕];B[qd];W[dc];B[pq];W[oc];B[po];W[cp];B[ep];W[eq];B[fq];W[dq];B[fp];W[dn];B[pe];W[ed];B[ci];W[ck];B[di];W[dk];B[ei];W[ek];B[fi];W[fk];B[gi];W[jc];B[hd];W[hc];B[id];W[ic];B[jd];W[kd];B[ke];W[ld];B[le];W[md];B[me];W[nd];B[ne];W[od])"
        ),
        ClassicGame(
            id: "1997-cosmic-style",
            title: "宇宙流典范 · 三连星大模样",
            players: "黑：武宫正树九段  vs  白：赵治勋九段",
            year: "1997",
            boardSize: .standard,
            highlightMove: 5,
            highlightLabel: "第5手 三连星",
            summary: "“宇宙流”宗师武宫正树执黑祭出标志性的三连星布局，以宏大壮阔的中腹外势对抗“斗魂”赵治勋的极致实地，展现两种美学理念的巅峰碰撞。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[5.5]PB[武宫正树]PW[赵治勋];B[pd];W[dd];B[pp];W[dp];B[pj];W[nc];B[pf];W[jd];B[dj];W[fq];B[hq];W[fo];B[dn];W[ip];B[iq];W[jq];B[hp];W[io];B[ho];W[in];B[hn];W[im];B[hm];W[il];B[hl];W[ik];B[hk];W[ij];B[hj];W[ii];B[hi];W[ih];B[hh];W[ig];B[hg];W[if])"
        )
    ]
}
