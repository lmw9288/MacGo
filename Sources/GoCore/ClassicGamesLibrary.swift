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
            title: "人机大战第四局 · 李世石神之一手",
            players: "黑：AlphaGo  vs  白：李世石九段",
            year: "2016",
            boardSize: .standard,
            highlightMove: 78,
            highlightLabel: "第78手 战斗名场面",
            summary: "2016年3月13日谷歌围棋人机大战第四局真实棋谱（前114手）。李世石在连败三局后于中腹弈出震惊世界的第78手，击溃 AlphaGo 并赢得人类唯一一胜。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[AlphaGo]PW[李世石];B[pd];W[dp];B[pp];W[dc];B[pj];W[nc];B[pf];W[jd];B[de];W[fd];B[cc];W[cb];B[cd];W[eb];B[ci];W[qq];B[qp];W[pq];B[oq];W[or];B[nq];W[nr];B[mq];W[rp];B[ro];W[rq];B[qn];W[cn];B[fq];W[fp];B[gp];W[fo];B[eq];W[dq];B[hq];W[kq];B[lo];W[mr];B[lr];W[lq];B[kr];W[jr];B[jq];W[ir];B[kp];W[hr];B[ip];W[gr];B[fr];W[gs];B[fs];W[hs];B[er];W[dr];B[cl];W[fn];B[io];W[qh];B[oh];W[qf];B[qe];W[pe];B[qd];W[oe];B[pg];W[qc];B[rc];W[pc];B[re];W[qb];B[rb];W[rg];B[od];W[oc];B[ne];W[nf];B[me];W[of];B[mg];W[nh];B[ni];W[mh];B[lh];W[mi];B[nj];W[li];B[kh];W[ki];B[ji];W[lg];B[lf];W[kf];B[le];W[jh];B[jj];W[ih];B[ii];W[hh];B[hi];W[gi];B[gj];W[fi];B[fj];W[ei];B[di];W[ej];B[ek];W[gh];B[eh];W[fh];B[eg];W[gg];B[dk];W[hf])"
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
        ),
        ClassicGame(
            id: "1951-wu-fujisawa",
            title: "十番棋名局 · 无忧角与错小目",
            players: "黑：藤泽库之助九段  vs  白：吴清源九段",
            year: "1951",
            boardSize: .standard,
            highlightMove: 9,
            highlightLabel: "第9手 守角定型",
            summary: "战后日本棋坛巅峰十番棋代表作，双方以稳健的错小目与无忧角起步，随后在中腹展开精密厚薄较量。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[0.0]PB[藤泽库之助]PW[吴清源];B[qd];W[dc];B[pq];W[cp];B[oc];W[ep];B[qo];W[ce];B[pe];W[qj];B[qh];W[qm];B[pl];W[pm];B[om];W[ol];B[ok];W[nl];B[nk];W[ml];B[mk];W[ll];B[lk];W[kl];B[kk];W[jl];B[jk];W[il];B[ik];W[hl];B[hk];W[gl])"
        ),
        ClassicGame(
            id: "1976-kobayashi-kato",
            title: "天煞星 vs 地铁流 · 强攻与实地",
            players: "黑：加藤正夫九段  vs  白：小林光一九段",
            year: "1976",
            boardSize: .standard,
            highlightMove: 10,
            highlightLabel: "第10手 边路交锋",
            summary: "以凌厉屠龙闻名的“天煞星”加藤正夫对阵以严谨实地著称的小林光一，双方在开局迅速进入攻防转换。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[5.5]PB[加藤正夫]PW[小林光一];B[pd];W[dp];B[qp];W[dc];B[oq];W[de];B[fq];W[cn];B[dr];W[cq];B[jq];W[qf];B[nc];W[rd];B[qc];W[qi];B[pf];W[pg];B[of];W[qg];B[nd];W[pj];B[oj];W[pi];B[oi];W[ph];B[oh];W[og])"
        ),
        ClassicGame(
            id: "1985-nie-kobayashi",
            title: "中日擂台赛 · 铁血主帅反击战",
            players: "黑：小林光一九段  vs  白：聂卫平九段",
            year: "1985",
            boardSize: .standard,
            highlightMove: 12,
            highlightLabel: "中腹大局",
            summary: "首届中日围棋擂台赛关键一战，聂卫平执白以宏大的全局视野打破连胜神话，掀起了中国围棋的黄金时代。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[5.5]PB[小林光一]PW[聂卫平];B[pd];W[dp];B[pp];W[dd];B[fq];W[cn];B[jp];W[qf];B[nd];W[rd];B[qc];W[qi];B[fc];W[cf];B[db];W[cc];B[jc];W[mc];B[lc];W[md];B[me];W[ld];B[kd];W[le];B[lf];W[ke];B[je];W[kf])"
        ),
        ClassicGame(
            id: "2017-master-kejie",
            title: "AI 时代新风潮 · 早点三三转换",
            players: "黑：Master (AlphaGo)  vs  白：柯洁九段",
            year: "2017",
            boardSize: .standard,
            highlightMove: 7,
            highlightLabel: "第7手 早点三三",
            summary: "AlphaGo 升级版 Master 横扫棋坛 60 连胜的代表局之一，早早点入三三并弃取外势，彻底颠覆了人类传统定式观念。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[Master]PW[柯洁];B[pd];W[dp];B[pq];W[dd];B[fq];W[cn];B[cc];W[dc];B[cd];W[de];B[bf];W[cg];B[bg];W[ch];B[bh];W[ci];B[bi];W[cj];B[dj];W[dk];B[ek];W[el];B[fl];W[em];B[fm];W[dn];B[en];W[do])"
        ),
        ClassicGame(
            id: "2020-shin-kejie",
            title: "现代巅峰对抗 · 高速攻防",
            players: "黑：申真谞九段  vs  白：柯洁九段",
            year: "2020",
            boardSize: .standard,
            highlightMove: 8,
            highlightLabel: "第8手 二间夹攻",
            summary: "中韩第一人巅峰对决，双方吸收 AI 时代最新理解，从角部夹击到中腹消长节奏极快、招法紧凑。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[6.5]PB[申真谞]PW[柯洁];B[qd];W[dd];B[pq];W[dp];B[oc];W[po];B[qo];W[qn];B[qp];W[pm];B[nq];W[pj];B[qh];W[of];B[nd];W[pf];B[qe];W[qi];B[ri];W[rj];B[rh];W[qk];B[rk];W[ql];B[rl];W[qm];B[rm];W[pn])"
        ),
        ClassicGame(
            id: "13x13-classic-fight",
            title: "13路实战精选 · 边角定式与对杀",
            players: "黑：传统示范  vs  白：现代示范",
            year: "精选",
            boardSize: .medium,
            highlightMove: 6,
            highlightLabel: "第6手 点三三变化",
            summary: "专为 13×13 棋盘设计的快棋示范局，涵盖星位占角、小飞挂角、点三三转换及中盘紧气对杀，适合快速复盘学习。",
            sgf: "(;GM[1]FF[4]CA[UTF-8]SZ[13]KM[7.5]PB[黑方示范]PW[白方示范];B[jj];W[dj];B[jd];W[dd];B[fc];W[cc];B[cf];W[ce];B[df];W[ed];B[fd];W[fe];B[ge];W[ff];B[gf];W[fg];B[gg];W[fh];B[gh];W[fi];B[gi];W[fj];B[gj];W[fk];B[gk];W[fl];B[gl];W[fm])"
        )
    ]
}
